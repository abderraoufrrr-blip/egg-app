-- EGG initial PostgreSQL schema for Supabase
create extension if not exists pgcrypto;
create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 username text not null unique check (username ~ '^[a-z0-9_]{3,24}$'),
 display_name text not null default 'EGG member' check (char_length(display_name) between 1 and 40),
 role text not null default 'member' check (role in ('member','owner')),
 created_at timestamptz not null default now()
);
create table if not exists public.posts (
 id uuid primary key default gen_random_uuid(),
 author_id uuid not null references public.profiles(id) on delete cascade,
 body text not null check (char_length(body) between 1 and 2000),
 created_at timestamptz not null default now()
);
create index if not exists posts_created_at_idx on public.posts(created_at desc);
create index if not exists posts_author_id_idx on public.posts(author_id);
alter table public.profiles enable row level security;
alter table public.posts enable row level security;
drop policy if exists "Profiles visible to everyone" on public.profiles;
create policy "Profiles visible to everyone" on public.profiles for select using (true);
drop policy if exists "Users create own profile" on public.profiles;
create policy "Users create own profile" on public.profiles for insert to authenticated with check (auth.uid() = id and role = 'member');
-- Prevent clients from changing their own role. Service-role SQL/admin changes can still promote the owner.
create or replace function public.prevent_profile_role_change()
returns trigger language plpgsql security definer set search_path = public
as $$
begin
 if auth.uid() is not null and new.role is distinct from old.role then
   raise exception 'Profile role cannot be changed by the account owner';
 end if;
 return new;
end;
$$;
drop trigger if exists protect_profile_role on public.profiles;
create trigger protect_profile_role before update on public.profiles
for each row execute function public.prevent_profile_role_change();

drop policy if exists "Users update own profile" on public.profiles;
create policy "Users update own profile" on public.profiles for update to authenticated using (auth.uid() = id) with check (auth.uid() = id);
drop policy if exists "Posts visible to everyone" on public.posts;
create policy "Posts visible to everyone" on public.posts for select using (true);
drop policy if exists "Authenticated users create own posts" on public.posts;
create policy "Authenticated users create own posts" on public.posts for insert to authenticated with check (auth.uid() = author_id);
drop policy if exists "Authors and owner delete posts" on public.posts;
create policy "Authors and owner delete posts" on public.posts for delete to authenticated using (auth.uid() = author_id or exists (select 1 from public.profiles where id = auth.uid() and role = 'owner'));
-- After creating your own EGG account, promote it to owner using its auth.users UUID:
-- update public.profiles set role = 'owner' where id = 'YOUR-AUTH-USER-UUID';
-- Never expose the Supabase service_role key in the browser.
