-- 20261208112306_harden_profiles_grants.sql
-- Harden function grants + konsolidasi policy SELECT pada profiles.
-- Menindaklanjuti security/performance advisor Supabase.

-- Trigger function tidak boleh dapat dipanggil lewat RPC.
revoke all on function public.handle_new_user() from public, anon, authenticated;

-- is_super_admin hanya dibutuhkan role authenticated untuk evaluasi RLS.
revoke all on function public.is_super_admin() from public, anon;
grant execute on function public.is_super_admin() to authenticated;

-- Gabungkan dua policy SELECT permissive menjadi satu
-- (hindari multiple permissive policies).
drop policy if exists profiles_select_own on public.profiles;
drop policy if exists profiles_select_super_admin on public.profiles;

create policy profiles_select
  on public.profiles
  for select
  to authenticated
  using (id = (select auth.uid()) or public.is_super_admin());
