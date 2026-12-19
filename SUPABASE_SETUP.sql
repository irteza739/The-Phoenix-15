-- The Phoenix-15: complete Supabase setup
-- Run this entire file once in Supabase Dashboard > SQL Editor.
-- Then create/sign up the admin user in Authentication > Users and add that user's UUID
-- to public.admins using the final INSERT statement below.

create extension if not exists pgcrypto;

-- Members
create table if not exists public.members (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  role text default 'Student',
  student_id text,
  whatsapp text,
  email text,
  facebook text,
  linkedin text,
  photo_url text,
  created_at timestamptz not null default now()
);

alter table public.members add column if not exists name text;
alter table public.members add column if not exists role text default 'Student';
alter table public.members add column if not exists student_id text;
alter table public.members add column if not exists whatsapp text;
alter table public.members add column if not exists email text;
alter table public.members add column if not exists facebook text;
alter table public.members add column if not exists linkedin text;
alter table public.members add column if not exists photo_url text;
alter table public.members add column if not exists created_at timestamptz not null default now();

-- Admin allow-list. Only add trusted administrator UUIDs here.
create table if not exists public.admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

-- Achievements
create table if not exists public.achievements (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text not null,
  achievement_date date,
  image_url text,
  created_at timestamptz not null default now()
);

alter table public.achievements add column if not exists image_url text;

-- Enable row-level security
alter table public.members enable row level security;
alter table public.admins enable row level security;
alter table public.achievements enable row level security;

-- Remove older policies with these names before recreating them
drop policy if exists "Public can view members" on public.members;
drop policy if exists "Admins can add members" on public.members;
drop policy if exists "Admins can update members" on public.members;
drop policy if exists "Admins can delete members" on public.members;
create policy "Public can view members" on public.members
  for select to anon, authenticated using (true);
create policy "Admins can add members" on public.members
  for insert to authenticated
  with check (exists (select 1 from public.admins a where a.user_id = (select auth.uid())));
create policy "Admins can update members" on public.members
  for update to authenticated
  using (exists (select 1 from public.admins a where a.user_id = (select auth.uid())))
  with check (exists (select 1 from public.admins a where a.user_id = (select auth.uid())));
create policy "Admins can delete members" on public.members
  for delete to authenticated
  using (exists (select 1 from public.admins a where a.user_id = (select auth.uid())));

drop policy if exists "Admins can view own admin row" on public.admins;
create policy "Admins can view own admin row" on public.admins
  for select to authenticated using (user_id = (select auth.uid()));

drop policy if exists "Anyone can view achievements" on public.achievements;
drop policy if exists "Admins can add achievements" on public.achievements;
drop policy if exists "Admins can delete achievements" on public.achievements;
create policy "Anyone can view achievements" on public.achievements
  for select to anon, authenticated using (true);
create policy "Admins can add achievements" on public.achievements
  for insert to authenticated
  with check (exists (select 1 from public.admins a where a.user_id = (select auth.uid())));
create policy "Admins can delete achievements" on public.achievements
  for delete to authenticated
  using (exists (select 1 from public.admins a where a.user_id = (select auth.uid())));

grant select on public.members to anon, authenticated;
grant insert, update, delete on public.members to authenticated;
grant select on public.admins to authenticated;
grant select on public.achievements to anon, authenticated;
grant insert, delete on public.achievements to authenticated;

-- Public profile photos; writes are restricted to allow-listed admins.
insert into storage.buckets (id, name, public)
values ('member-photos', 'member-photos', true)
on conflict (id) do update set public = excluded.public;

drop policy if exists "Public can view member photos" on storage.objects;
drop policy if exists "Admins can upload member photos" on storage.objects;
drop policy if exists "Admins can update member photos" on storage.objects;
drop policy if exists "Admins can delete member photos" on storage.objects;
create policy "Public can view member photos" on storage.objects
  for select to anon, authenticated using (bucket_id = 'member-photos');
create policy "Admins can upload member photos" on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'member-photos'
    and exists (select 1 from public.admins a where a.user_id = (select auth.uid()))
  );
create policy "Admins can update member photos" on storage.objects
  for update to authenticated
  using (
    bucket_id = 'member-photos'
    and exists (select 1 from public.admins a where a.user_id = (select auth.uid()))
  )
  with check (
    bucket_id = 'member-photos'
    and exists (select 1 from public.admins a where a.user_id = (select auth.uid()))
  );
create policy "Admins can delete member photos" on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'member-photos'
    and exists (select 1 from public.admins a where a.user_id = (select auth.uid()))
  );

-- AFTER creating your admin account in Authentication > Users, run this separately:
-- Replace the UUID below with that user's actual User UID. Never use an email here.
-- insert into public.admins (user_id) values ('00000000-0000-0000-0000-000000000000');
