/**
 * The Phoenix-15 member storage API (Google Apps Script).
 * Deploy as a Web App: Execute as "Me", access "Anyone".
 * Paste the deployed /exec URL into PHOENIX_API_URL in index.html.
 */
const SHEET_NAME = "Members";
const HEADERS = ["id","name","role","student_id","email","whatsapp","facebook","linkedin","created_at"];

function getSheet_() {
  const props = PropertiesService.getScriptProperties();
  let id = props.getProperty("SPREADSHEET_ID");
  let book;
  if (id) {
    book = SpreadsheetApp.openById(id);
  } else {
    book = SpreadsheetApp.create("The Phoenix-15 Members");
    props.setProperty("SPREADSHEET_ID", book.getId());
  }
  let sheet = book.getSheetByName(SHEET_NAME);
  if (!sheet) sheet = book.insertSheet(SHEET_NAME);
  if (sheet.getLastRow() === 0) {
    sheet.appendRow(HEADERS);
    sheet.setFrozenRows(1);
  }
  return sheet;
}

function doGet(e) {
  const callback = String((e && e.parameter && e.parameter.callback) || "");
  const action = String((e && e.parameter && e.parameter.action) || "list");
  let result;
  try {
    if (action !== "list") throw new Error("Unsupported action");
    const sheet = getSheet_();
    const rows = sheet.getDataRange().getValues();
    const headers = rows.shift() || [];
    const members = rows.filter(row => row[1]).map(row => {
      const item = {};
      headers.forEach((key, index) => item[key] = row[index] instanceof Date ? row[index].toISOString() : row[index]);
      return item;
    });
    result = {ok:true, members:members};
  } catch (err) {
    result = {ok:false, error:String(err && err.message || err)};
  }
  const json = JSON.stringify(result);
  if (callback && /^[A-Za-z_$][0-9A-Za-z_$]*$/.test(callback)) {
    return ContentService.createTextOutput(callback + "(" + json + ");")
      .setMimeType(ContentService.MimeType.JAVASCRIPT);
  }
  return ContentService.createTextOutput(json).setMimeType(ContentService.MimeType.JSON);
}

function doPost(e) {
  try {
    const body = JSON.parse((e && e.postData && e.postData.contents) || "{}");
    if (body.action !== "add" || !body.member) throw new Error("Invalid submission");
    const m = body.member;
    const name = String(m.name || "").trim().slice(0,100);
    if (!name) throw new Error("Name is required");
    const sheet = getSheet_();
    const lock = LockService.getScriptLock();
    lock.waitLock(10000);
    try {
      sheet.appendRow([
        Utilities.getUuid(), name, "Student",
        String(m.student_id || "").slice(0,40),
        String(m.email || "").slice(0,254),
        String(m.whatsapp || "").slice(0,30),
        String(m.facebook || "").slice(0,500),
        String(m.linkedin || "").slice(0,500),
        new Date()
      ]);
    } finally {
      lock.releaseLock();
    }
    return ContentService.createTextOutput(JSON.stringify({ok:true}))
      .setMimeType(ContentService.MimeType.JSON);
  } catch (err) {
    return ContentService.createTextOutput(JSON.stringify({ok:false,error:String(err && err.message || err)}))
      .setMimeType(ContentService.MimeType.JSON);
  }
}
