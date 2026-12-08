-- 20261208112222_create_profiles.sql
-- Fondasi identitas aplikasi: enum role/status, profiles, trigger signup, RLS dasar.

-- Enum tertutup -------------------------------------------------------------
create type public.user_role as enum ('super_admin', 'business');
create type public.account_status as enum ('active', 'disabled');
create type public.verification_status as enum ('pending', 'verified', 'rejected', 'suspended');

-- updated_at ---------------------------------------------------------------
create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- Profil -------------------------------------------------------------------
create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text not null check (char_length(full_name) between 2 and 120),
  email text not null,
  phone text,
  role public.user_role not null default 'business',
  account_status public.account_status not null default 'active',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create unique index profiles_email_lower_idx
  on public.profiles (lower(email));

create trigger profiles_set_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

-- Helper otorisasi (aman dipakai di RLS) -----------------------------------
create or replace function public.is_super_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.profiles p
    where p.id = auth.uid()
      and p.role = 'super_admin'
      and p.account_status = 'active'
  );
$$;

revoke all on function public.is_super_admin() from public;
grant execute on function public.is_super_admin() to authenticated;

-- Pembuatan profil otomatis saat signup ------------------------------------
-- Role SELALU 'business'. Tidak pernah dibaca dari metadata client.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  fallback_name text;
begin
  fallback_name := split_part(coalesce(new.email, ''), '@', 1);
  if char_length(fallback_name) < 2 then
    fallback_name := 'Pengguna';
  end if;

  insert into public.profiles (id, full_name, email, phone, role, account_status)
  values (
    new.id,
    left(
      coalesce(
        nullif(trim(new.raw_user_meta_data ->> 'full_name'), ''),
        fallback_name
      ),
      120
    ),
    lower(new.email),
    nullif(trim(new.raw_user_meta_data ->> 'phone'), ''),
    'business',
    'active'
  )
  on conflict (id) do nothing;

  return new;
end;
$$;

revoke all on function public.handle_new_user() from public;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- RLS ----------------------------------------------------------------------
alter table public.profiles enable row level security;

create policy profiles_select_own
  on public.profiles
  for select
  to authenticated
  using (id = (select auth.uid()));

create policy profiles_select_super_admin
  on public.profiles
  for select
  to authenticated
  using (public.is_super_admin());

create policy profiles_update_own
  on public.profiles
  for update
  to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

-- Hak kolom: user hanya boleh mengubah nama & telepon.
revoke all on public.profiles from anon, authenticated;
grant select on public.profiles to authenticated;
grant update (full_name, phone) on public.profiles to authenticated;
