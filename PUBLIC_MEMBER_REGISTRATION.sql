-- Enable public self-registration for The Phoenix-15.
-- Run this once in Supabase Dashboard > SQL Editor for the project used by index.html.
-- Anyone can submit a profile; submitted profiles are immediately visible because
-- the existing "Public can view members" SELECT policy allows public reads.

drop policy if exists "Anyone can submit member profiles" on public.members;

create policy "Anyone can submit member profiles"
on public.members
for insert
to anon, authenticated
with check (
  length(trim(name)) between 2 and 100
  and (email is null or length(email) <= 254)
  and (student_id is null or length(student_id) <= 40)
);

grant insert on public.members to anon, authenticated;
