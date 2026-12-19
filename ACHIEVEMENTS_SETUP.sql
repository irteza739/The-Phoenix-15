-- Phoenix-15 batch achievements
create table if not exists public.achievements (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text not null,
  achievement_date date,
  image_url text,
  created_at timestamptz not null default now()
);

alter table public.achievements add column if not exists image_url text;

alter table public.achievements enable row level security;

drop policy if exists "Anyone can view achievements" on public.achievements;
create policy "Anyone can view achievements"
on public.achievements for select
to anon, authenticated
using (true);

drop policy if exists "Admins can add achievements" on public.achievements;
create policy "Admins can add achievements"
on public.achievements for insert
to authenticated
with check (
  exists (
    select 1 from public.admins
    where admins.user_id = (select auth.uid())
  )
);

drop policy if exists "Admins can delete achievements" on public.achievements;
create policy "Admins can delete achievements"
on public.achievements for delete
to authenticated
using (
  exists (
    select 1 from public.admins
    where admins.user_id = (select auth.uid())
  )
);

grant select on public.achievements to anon, authenticated;
grant insert, delete on public.achievements to authenticated;
