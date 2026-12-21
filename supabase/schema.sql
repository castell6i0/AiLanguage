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

alter table public.profiles add column if not exists level text not null default 'beginner'
  check (level in ('beginner', 'intermediate', 'advanced'));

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
grant update (display_name, avatar, daily_goal, level, photo_path) on public.profiles to authenticated;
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

-- Finished conversations -------------------------------------------------------

create table if not exists public.conversations (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  scenario text not null check (char_length(scenario) between 1 and 50),
  turns jsonb not null check (jsonb_typeof(turns) = 'array' and octet_length(turns::text) <= 200000),
  feedback jsonb not null check (jsonb_typeof(feedback) = 'object' and octet_length(feedback::text) <= 50000),
  created_at timestamptz not null default now()
);

create index if not exists conversations_user_created on public.conversations (user_id, created_at);

alter table public.conversations enable row level security;

drop policy if exists "conversations: read own" on public.conversations;
create policy "conversations: read own" on public.conversations
  for select to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "conversations: add own" on public.conversations;
create policy "conversations: add own" on public.conversations
  for insert to authenticated
  with check ((select auth.uid()) = user_id);

revoke all on public.conversations from anon, authenticated;
grant select on public.conversations to authenticated;
grant insert (scenario, turns, feedback) on public.conversations to authenticated;

-- Saved words (flashcards) -----------------------------------------------------

create table if not exists public.user_words (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  word text not null check (char_length(word) between 1 and 80),
  ipa text not null check (char_length(ipa) <= 80),
  part_of_speech text not null check (char_length(part_of_speech) <= 40),
  definition text not null check (char_length(definition) <= 400),
  example text not null check (char_length(example) <= 400),
  source text not null check (source in ('vocab', 'feedback')),
  status text not null default 'learning' check (status in ('learning', 'known')),
  review_count int not null default 0 check (review_count >= 0),
  last_reviewed_at timestamptz,
  created_at timestamptz not null default now()
);

create unique index if not exists user_words_user_word on public.user_words (user_id, lower(word));
create index if not exists user_words_user_status on public.user_words (user_id, status);

alter table public.user_words enable row level security;

drop policy if exists "user_words: read own" on public.user_words;
create policy "user_words: read own" on public.user_words
  for select to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "user_words: add own" on public.user_words;
create policy "user_words: add own" on public.user_words
  for insert to authenticated
  with check ((select auth.uid()) = user_id);

revoke all on public.user_words from anon, authenticated;
grant select on public.user_words to authenticated;
grant insert (word, ipa, part_of_speech, definition, example, source) on public.user_words to authenticated;

drop policy if exists "user_words: review own" on public.user_words;
create policy "user_words: review own" on public.user_words
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

grant update (status, last_reviewed_at) on public.user_words to authenticated;

-- Grammar quiz rounds ----------------------------------------------------------

create table if not exists public.quiz_attempts (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  score int not null check (score >= 0),
  total int not null check (total between 1 and 50 and score <= total),
  answers jsonb not null check (jsonb_typeof(answers) = 'array' and octet_length(answers::text) <= 10000),
  created_at timestamptz not null default now()
);

create index if not exists quiz_attempts_user_created on public.quiz_attempts (user_id, created_at);

alter table public.quiz_attempts enable row level security;

drop policy if exists "quiz_attempts: read own" on public.quiz_attempts;
create policy "quiz_attempts: read own" on public.quiz_attempts
  for select to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "quiz_attempts: add own" on public.quiz_attempts;
create policy "quiz_attempts: add own" on public.quiz_attempts
  for insert to authenticated
  with check ((select auth.uid()) = user_id);

revoke all on public.quiz_attempts from anon, authenticated;
grant select on public.quiz_attempts to authenticated;
grant insert (score, total, answers) on public.quiz_attempts to authenticated;
