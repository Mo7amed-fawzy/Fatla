do $$
begin
  if not exists (
    select 1 from auth.users where lower(email) = 'f65771969@gmail.com'
  ) then
    raise exception 'Create the Fatla tailor Auth account before applying this migration';
  end if;
end;
$$;

create table if not exists public.tailor_accounts (
  user_id uuid primary key references auth.users(id) on delete cascade
);

create table if not exists public.clothing_orders (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  customer_name text not null check (char_length(customer_name) between 1 and 120),
  item_name text not null check (char_length(item_name) between 1 and 120),
  details text not null default '' check (char_length(details) <= 2000),
  status text not null default 'pending' check (status in ('pending', 'in_progress', 'ready', 'delivered')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists clothing_orders_customer_created_idx
  on public.clothing_orders (customer_id, created_at desc);

create index if not exists clothing_orders_created_idx
  on public.clothing_orders (created_at desc);

create or replace function public.set_clothing_order_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists clothing_order_updated_at on public.clothing_orders;
create trigger clothing_order_updated_at
before update on public.clothing_orders
for each row execute function public.set_clothing_order_updated_at();

alter table public.tailor_accounts enable row level security;
alter table public.clothing_orders enable row level security;

revoke all on public.tailor_accounts from anon, authenticated;
revoke all on public.clothing_orders from anon, authenticated;

grant select on public.tailor_accounts to authenticated;
grant select on public.clothing_orders to authenticated;
grant insert (customer_name, item_name, details) on public.clothing_orders to authenticated;
grant update (status) on public.clothing_orders to authenticated;

drop policy if exists "tailor reads own role" on public.tailor_accounts;
create policy "tailor reads own role"
on public.tailor_accounts for select to authenticated
using (user_id = (select auth.uid()));

drop policy if exists "customer and tailor read orders" on public.clothing_orders;
create policy "customer and tailor read orders"
on public.clothing_orders for select to authenticated
using (
  customer_id = (select auth.uid())
  or exists (
    select 1 from public.tailor_accounts
    where user_id = (select auth.uid())
  )
);

drop policy if exists "customer creates own order" on public.clothing_orders;
create policy "customer creates own order"
on public.clothing_orders for insert to authenticated
with check (customer_id = (select auth.uid()) and status = 'pending');

drop policy if exists "tailor updates order status" on public.clothing_orders;
create policy "tailor updates order status"
on public.clothing_orders for update to authenticated
using (
  exists (
    select 1 from public.tailor_accounts
    where user_id = (select auth.uid())
  )
)
with check (
  exists (
    select 1 from public.tailor_accounts
    where user_id = (select auth.uid())
  )
);

insert into public.tailor_accounts (user_id)
select id from auth.users
where lower(email) = 'f65771969@gmail.com'
on conflict (user_id) do nothing;

do $$
begin
  if not exists (
    select 1 from public.tailor_accounts ta
    join auth.users u on u.id = ta.user_id
    where lower(u.email) = 'f65771969@gmail.com'
  ) then
    raise exception 'Fatla tailor role was not assigned';
  end if;
  if not exists (
    select 1 from pg_class
    where oid = 'public.clothing_orders'::regclass and relrowsecurity
  ) then
    raise exception 'Row level security is not enabled for Fatla orders';
  end if;
end;
$$;
