alter table public.clothing_orders
  add column if not exists items jsonb not null default '[]'::jsonb;

update public.clothing_orders
set items = jsonb_build_array(
  jsonb_build_object(
    'id', id::text || '-legacy',
    'name', item_name,
    'details', details,
    'image_paths', to_jsonb(image_paths)
  )
)
where items = '[]'::jsonb;

alter table public.clothing_orders
  add constraint clothing_orders_item_count_check
  check (
    jsonb_typeof(items) = 'array'
    and jsonb_array_length(items) between 1 and 30
  );

alter table public.clothing_orders
  drop constraint clothing_orders_image_count_check;

alter table public.clothing_orders
  add constraint clothing_orders_image_count_check
  check (cardinality(image_paths) <= 30);

grant insert (items) on public.clothing_orders to authenticated;

create unique index if not exists clothing_orders_one_open_order_per_customer_idx
on public.clothing_orders (customer_id);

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
  o.updated_at,
  o.image_paths,
  o.tailor_archived_at,
  o.items
from public.clothing_orders o
left join public.customer_profiles p on p.user_id = o.customer_id;

revoke all on public.order_overview from anon, authenticated;
grant select on public.order_overview to authenticated;

update storage.buckets
set file_size_limit = 512000
where id = 'order-photos';

do $$
begin
  if not exists (
    select 1 from storage.buckets
    where id = 'order-photos'
      and public = false
      and file_size_limit = 512000
  ) then
    raise exception 'order-photos must be private with a 500 KiB limit';
  end if;
end;
$$;
