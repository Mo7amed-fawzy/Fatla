create table if not exists public.customer_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  customer_number bigint generated always as identity unique,
  display_name text not null check (char_length(display_name) between 1 and 120),
  created_at timestamptz not null default now()
);

alter table public.customer_profiles enable row level security;

revoke all on public.customer_profiles from anon, authenticated;
grant select on public.customer_profiles to authenticated;
grant insert (user_id, display_name) on public.customer_profiles to authenticated;
grant update (display_name) on public.customer_profiles to authenticated;

create policy "customer or tailor reads profile"
on public.customer_profiles for select to authenticated
using (
  user_id = (select auth.uid())
  or exists (
    select 1 from public.tailor_accounts
    where user_id = (select auth.uid())
  )
);

create policy "customer creates own profile"
on public.customer_profiles for insert to authenticated
with check (user_id = (select auth.uid()));

create policy "customer updates own name"
on public.customer_profiles for update to authenticated
using (user_id = (select auth.uid()))
with check (user_id = (select auth.uid()));

create or replace view public.order_overview
with (security_invoker = true)
as
select
  o.id,
  o.customer_id,
  coalesce(p.display_name, o.customer_name) as customer_name,
  p.customer_number,
  o.item_name,
  o.details,
  o.status,
  o.created_at,
  o.updated_at
from public.clothing_orders o
left join public.customer_profiles p on p.user_id = o.customer_id;

revoke all on public.order_overview from anon, authenticated;
grant select on public.order_overview to authenticated;

create or replace function public.registered_customer_count()
returns bigint
language sql
stable
security invoker
set search_path = ''
as $$
  select count(*) from public.customer_profiles;
$$;

revoke all on function public.registered_customer_count() from public, anon;
grant execute on function public.registered_customer_count() to authenticated;

do $$
begin
  if not exists (
    select 1 from pg_class
    where oid = 'public.customer_profiles'::regclass and relrowsecurity
  ) then
    raise exception 'Customer profiles must have RLS enabled';
  end if;
end;
$$;
