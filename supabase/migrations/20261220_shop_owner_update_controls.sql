-- Restrict direct updates of shop business records to the shop's own owner/admin.
-- Keep operational inserts and stage/QC/challan RPCs available to assigned shop roles.
drop policy if exists u on public.attendance;
create policy attendance_update_owner_admin on public.attendance
 for update to authenticated
 using (public.has_role(shop_id, array['owner','admin']::public.app_role[]))
 with check (public.has_role(shop_id, array['owner','admin']::public.app_role[]));

drop policy if exists u on public.customers;
create policy customers_update_owner_admin on public.customers
 for update to authenticated
 using (public.has_role(shop_id, array['owner','admin']::public.app_role[]))
 with check (public.has_role(shop_id, array['owner','admin']::public.app_role[]));

drop policy if exists u on public.items;
create policy items_update_owner_admin on public.items
 for update to authenticated
 using (public.has_role(shop_id, array['owner','admin']::public.app_role[]))
 with check (public.has_role(shop_id, array['owner','admin']::public.app_role[]));

drop policy if exists u on public.orders;
create policy orders_update_owner_admin on public.orders
 for update to authenticated
 using (public.has_role(shop_id, array['owner','admin']::public.app_role[]))
 with check (public.has_role(shop_id, array['owner','admin']::public.app_role[]));

drop policy if exists u on public.shop_settings;
create policy shop_settings_update_owner_admin on public.shop_settings
 for update to authenticated
 using (public.has_role(shop_id, array['owner','admin']::public.app_role[]))
 with check (public.has_role(shop_id, array['owner','admin']::public.app_role[]));

drop policy if exists shops_update_owner_admin on public.shops;
create policy shops_update_owner_admin on public.shops
 for update to authenticated
 using (public.has_role(id, array['owner','admin']::public.app_role[]))
 with check (public.has_role(id, array['owner','admin']::public.app_role[]));

drop policy if exists u on public.suppliers;
create policy suppliers_update_owner_admin on public.suppliers
 for update to authenticated
 using (public.has_role(shop_id, array['owner','admin']::public.app_role[]))
 with check (public.has_role(shop_id, array['owner','admin']::public.app_role[]));

drop policy if exists u on public.worker_pay;
create policy worker_pay_update_owner_admin on public.worker_pay
 for update to authenticated
 using (public.has_role(shop_id, array['owner','admin']::public.app_role[]))
 with check (public.has_role(shop_id, array['owner','admin']::public.app_role[]));

drop policy if exists u on public.workers;
create policy workers_update_owner_admin on public.workers
 for update to authenticated
 using (public.has_role(shop_id, array['owner','admin']::public.app_role[]))
 with check (public.has_role(shop_id, array['owner','admin']::public.app_role[]));

drop policy if exists u on public.members;
create policy members_update_owner_only on public.members
 for update to authenticated
 using (public.has_role(shop_id, array['owner']::public.app_role[]) and user_id <> (select auth.uid()))
 with check (public.has_role(shop_id, array['owner']::public.app_role[]));
