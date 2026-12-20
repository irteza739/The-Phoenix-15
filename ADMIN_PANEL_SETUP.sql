-- Phoenix-15 admin panel additions
-- Run this in Supabase SQL Editor after the existing SUPABASE_SETUP.sql.

create table if not exists public.site_content (
  key text primary key,
  value text not null default '',
  updated_at timestamptz not null default now()
);
alter table public.site_content enable row level security;

drop policy if exists "Public can read site content" on public.site_content;
create policy "Public can read site content"
on public.site_content for select to anon, authenticated using (true);

drop policy if exists "Admins can manage site content" on public.site_content;
create policy "Admins can manage site content"
on public.site_content for all to authenticated
using (exists (select 1 from public.admins a where a.user_id = (select auth.uid())))
with check (exists (select 1 from public.admins a where a.user_id = (select auth.uid())));

grant select on public.site_content to anon, authenticated;
grant insert, update, delete on public.site_content to authenticated;

drop policy if exists "Admins can update achievements" on public.achievements;
create policy "Admins can update achievements"
on public.achievements for update to authenticated
using (exists (select 1 from public.admins a where a.user_id = (select auth.uid())))
with check (exists (select 1 from public.admins a where a.user_id = (select auth.uid())));
grant update on public.achievements to authenticated;

-- Optional: seed editable website text. The admin panel can change these values.
insert into public.site_content(key,value) values
('tagline','Ready To Rise'),
('intro','Meet The Phoenix-15 — a team of learners growing through code, creativity, and collaboration. Get to know the people behind the name.'),
('about_heading','One batch.\nMany possibilities.'),
('about_text','The Phoenix-15 is a CSE student batch built on friendship, learning, creativity, and shared ambition. This page brings our batch members together and celebrates the journey we share.')
on conflict (key) do nothing;
