-- AiLanguage database schema for Supabase.
-- Run once in Supabase Dashboard > SQL Editor. Safe to run again.

-- Profiles ------------------------------------------------------------------

create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  email text not null,
  display_name text not null check (char_length(trim(display_name)) between 1 and 40),
  avatar text not null default 'lavender'
    check (avatar in ('lavender', 'peach', 'mint', 'sky', 'lemon')),
  daily_goal int not null default 10 check (daily_goal between 1 and 50),
  photo_path text check (photo_path is null or photo_path like id::text || '/%'),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

drop policy if exists "profiles: read own" on public.profiles;
create policy "profiles: read own" on public.profiles
  for select to authenticated
  using ((select auth.uid()) = id);

drop policy if exists "profiles: create own" on public.profiles;
create policy "profiles: create own" on public.profiles
  for insert to authenticated
  with check ((select auth.uid()) = id and email = (select auth.jwt() ->> 'email'));

drop policy if exists "profiles: update own" on public.profiles;
create policy "profiles: update own" on public.profiles
  for update to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

-- No delete policy: profiles go away only when the auth user is deleted.

-- The app may only change these columns; id, email and timestamps stay server-owned.
revoke update on public.profiles from anon, authenticated;
grant update (display_name, avatar, daily_goal, photo_path) on public.profiles to authenticated;
revoke all on public.profiles from anon;

create or replace function public.touch_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists profiles_touch_updated_at on public.profiles;
create trigger profiles_touch_updated_at
  before update on public.profiles
  for each row execute function public.touch_updated_at();

-- Create the profile row as soon as someone signs up, even before they confirm their email.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, email, display_name)
  values (
    new.id,
    new.email,
    left(coalesce(nullif(trim(new.raw_user_meta_data ->> 'display_name'), ''), split_part(new.email, '@', 1)), 40)
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Avatar photos ---------------------------------------------------------------
-- Private bucket, 1 MB per file, images only. Each user can only see and change files in their own "{uid}/" folder.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('avatars', 'avatars', false, 1048576, array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do update
  set public = excluded.public,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "avatars: read own" on storage.objects;
create policy "avatars: read own" on storage.objects
  for select to authenticated
  using (bucket_id = 'avatars' and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "avatars: upload own" on storage.objects;
create policy "avatars: upload own" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'avatars' and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "avatars: update own" on storage.objects;
create policy "avatars: update own" on storage.objects
  for update to authenticated
  using (bucket_id = 'avatars' and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "avatars: delete own" on storage.objects;
create policy "avatars: delete own" on storage.objects
  for delete to authenticated
  using (bucket_id = 'avatars' and (storage.foldername(name))[1] = (select auth.uid())::text);

-- Learning activities ----------------------------------------------------------

create table if not exists public.activities (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  kind text not null check (kind in ('turn', 'word', 'card', 'quiz')),
  ref text check (ref is null or char_length(ref) <= 100),
  created_at timestamptz not null default now()
);

create index if not exists activities_user_created on public.activities (user_id, created_at);

alter table public.activities enable row level security;

drop policy if exists "activities: read own" on public.activities;
create policy "activities: read own" on public.activities
  for select to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "activities: add own" on public.activities;
create policy "activities: add own" on public.activities
  for insert to authenticated
  with check ((select auth.uid()) = user_id);

-- Only kind and ref come from the app, so nobody can backdate a row to fake a streak.
revoke all on public.activities from anon, authenticated;
grant select on public.activities to authenticated;
grant insert (kind, ref) on public.activities to authenticated;

create or replace function public.activity_daily_counts(since_days int default 365)
returns table (day date, n int)
language sql
stable
security invoker
set search_path = ''
as $$
  select (a.created_at at time zone 'Asia/Ho_Chi_Minh')::date, count(*)::int
  from public.activities a
  where a.user_id = (select auth.uid())
    and a.created_at >= now() - make_interval(days => least(greatest(since_days, 1), 366))
  group by 1
  order by 1 desc;
$$;

revoke execute on function public.activity_daily_counts(int) from public, anon;
grant execute on function public.activity_daily_counts(int) to authenticated;
