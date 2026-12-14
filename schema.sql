-- Run in Supabase SQL Editor. Creates catalog and private user features.
create extension if not exists pgcrypto;
create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 display_name text, avatar_url text, created_at timestamptz not null default now()
);
create table if not exists public.user_roles (
 user_id uuid primary key references auth.users(id) on delete cascade,
 role text not null check (role in ('user','admin')) default 'user'
);
create table if not exists public.catalog (
 id uuid primary key default gen_random_uuid(),
 title text not null, description text, content_type text not null check(content_type in ('movie','series','episode')),
 release_year integer check(release_year between 1888 and 2100), tmdb_id bigint,
 video_url text, poster_url text, published boolean not null default false,
 created_by uuid references auth.users(id), created_at timestamptz not null default now()
);
create index if not exists catalog_published_idx on public.catalog(published,created_at desc);
create index if not exists catalog_tmdb_idx on public.catalog(tmdb_id);
create table if not exists public.watchlist (
 user_id uuid not null references auth.users(id) on delete cascade,
 tmdb_id bigint not null, media_type text not null check(media_type in ('movie','tv')),
 title text not null, poster_path text, created_at timestamptz not null default now(),
 primary key(user_id,tmdb_id,media_type)
);
create table if not exists public.playback_progress (
 user_id uuid not null references auth.users(id) on delete cascade,
 catalog_id uuid not null references public.catalog(id) on delete cascade,
 position_seconds integer not null default 0 check(position_seconds>=0),
 duration_seconds integer check(duration_seconds is null or duration_seconds>=0),
 updated_at timestamptz not null default now(), primary key(user_id,catalog_id)
);
create or replace function public.is_admin() returns boolean language sql stable security definer set search_path=public as $$
 select exists(select 1 from public.user_roles where user_id=auth.uid() and role='admin');
$$;
alter table public.profiles enable row level security;
alter table public.user_roles enable row level security;
alter table public.catalog enable row level security;
alter table public.watchlist enable row level security;
alter table public.playback_progress enable row level security;
create policy "profile owner reads and edits" on public.profiles for all using(id=auth.uid()) with check(id=auth.uid());
create policy "users read own role" on public.user_roles for select using(user_id=auth.uid());
create policy "published catalog visible" on public.catalog for select using(published=true or public.is_admin());
create policy "admins manage catalog" on public.catalog for all using(public.is_admin()) with check(public.is_admin());
create policy "watchlist private" on public.watchlist for all using(user_id=auth.uid()) with check(user_id=auth.uid());
create policy "progress private" on public.playback_progress for all using(user_id=auth.uid()) with check(user_id=auth.uid());
-- Create a Storage bucket named 'media' in Supabase Dashboard and set it PRIVATE.
-- Storage policies: admins may upload/read/delete objects; do not make video files public.
create policy "admin upload media" on storage.objects for insert to authenticated with check(bucket_id='media' and public.is_admin());
create policy "admin read media" on storage.objects for select to authenticated using(bucket_id='media' and public.is_admin());
create policy "admin delete media" on storage.objects for delete to authenticated using(bucket_id='media' and public.is_admin());
-- Bootstrap an administrator manually after creating the account:
-- insert into public.user_roles(user_id,role) values ('AUTH-USER-UUID','admin');
