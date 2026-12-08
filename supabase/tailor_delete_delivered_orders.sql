grant delete on public.clothing_orders to authenticated;

drop policy if exists "tailor deletes delivered archived order"
on public.clothing_orders;
create policy "tailor deletes delivered archived order"
on public.clothing_orders for delete to authenticated
using (
  status = 'delivered'
  and tailor_archived_at is not null
  and exists (
    select 1 from public.tailor_accounts
    where user_id = (select auth.uid())
  )
);

drop policy if exists "tailor removes delivered order photos"
on storage.objects;
create policy "tailor removes delivered order photos"
on storage.objects for delete to authenticated
using (
  bucket_id = 'order-photos'
  and exists (
    select 1 from public.tailor_accounts
    where user_id = (select auth.uid())
  )
  and exists (
    select 1 from public.clothing_orders o
    where o.id::text = (storage.foldername(name))[2]
      and o.status = 'delivered'
      and o.tailor_archived_at is not null
      and name = any(o.image_paths)
  )
);
