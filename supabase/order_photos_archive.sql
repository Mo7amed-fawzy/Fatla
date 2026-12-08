alter table public.clothing_orders
  add column if not exists image_paths text[] not null default '{}',
  add column if not exists tailor_archived_at timestamptz;

alter table public.clothing_orders
  add constraint clothing_orders_image_count_check
  check (cardinality(image_paths) <= 3);

grant insert (id, image_paths) on public.clothing_orders to authenticated;
grant update (tailor_archived_at) on public.clothing_orders to authenticated;
grant delete on public.clothing_orders to authenticated;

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
  and (status <> 'delivered' or tailor_archived_at is not null)
);

create policy "customer deletes closed or new order"
on public.clothing_orders for delete to authenticated
using (
  customer_id = (select auth.uid())
  and (
    status = 'pending'
    or (status = 'delivered' and tailor_archived_at is not null)
  )
);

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
  o.tailor_archived_at
from public.clothing_orders o
left join public.customer_profiles p on p.user_id = o.customer_id;

revoke all on public.order_overview from anon, authenticated;
grant select on public.order_overview to authenticated;

insert into storage.buckets (
  id, name, public, file_size_limit, allowed_mime_types
)
values (
  'order-photos', 'order-photos', false, 2097152,
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do nothing;

do $$
begin
  if not exists (
    select 1 from storage.buckets
    where id = 'order-photos'
      and public = false
      and file_size_limit = 2097152
  ) then
    raise exception 'order-photos must be a private bucket with a 2 MB limit';
  end if;
end;
$$;

create policy "customer uploads referenced order photo"
on storage.objects for insert to authenticated
with check (
  bucket_id = 'order-photos'
  and (storage.foldername(name))[1] = (select auth.uid()::text)
  and exists (
    select 1 from public.clothing_orders o
    where o.customer_id = (select auth.uid())
      and o.id::text = (storage.foldername(name))[2]
      and name = any(o.image_paths)
  )
);

create policy "customer and tailor read order photo"
on storage.objects for select to authenticated
using (
  bucket_id = 'order-photos'
  and (
    (storage.foldername(name))[1] = (select auth.uid()::text)
    or exists (
      select 1 from public.tailor_accounts
      where user_id = (select auth.uid())
    )
  )
);

create policy "customer removes own order photo"
on storage.objects for delete to authenticated
using (
  bucket_id = 'order-photos'
  and owner_id = (select auth.uid()::text)
  and (storage.foldername(name))[1] = (select auth.uid()::text)
);
