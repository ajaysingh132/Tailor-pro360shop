-- Public storefront configuration, guest order requests, and tenant-isolated public media.
create table if not exists public.storefront_settings (
 shop_id uuid primary key references public.shops(id) on delete cascade,
 slug text not null unique check (slug ~ '^[a-z0-9][a-z0-9-]{2,49}$'),
 public_enabled boolean not null default false,
 business_name text not null,
 tagline text, about text, public_phone text, public_address text, service_area text,
 pickup_enabled boolean not null default true,
 home_delivery_enabled boolean not null default true,
 delivery_fee numeric(10,2) not null default 0 check (delivery_fee >= 0),
 min_order_amount numeric(10,2) not null default 0 check (min_order_amount >= 0),
 delivery_instructions text,
 payment_options text[] not null default array['pay_at_store','cash_on_delivery']::text[],
 created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
 constraint storefront_payment_options_check check(payment_options <@ array['pay_at_store','cash_on_delivery']::text[])
);
create table if not exists public.storefront_orders (
 id uuid primary key default gen_random_uuid(),
 shop_id uuid not null references public.shops(id) on delete cascade,
 storefront_slug text not null,
 customer_name text not null check(length(trim(customer_name)) between 2 and 100),
 customer_phone text not null check(customer_phone ~ '^[0-9]{10}$'),
 delivery_method text not null check(delivery_method in ('store_pickup','local_home_delivery')),
 delivery_address text, requested_date date,
 item_description text not null check(length(trim(item_description)) between 2 and 2000),
 quantity integer not null default 1 check(quantity between 1 and 1000),
 quoted_amount numeric(10,2) check(quoted_amount is null or quoted_amount >= 0),
 delivery_fee numeric(10,2) not null default 0 check(delivery_fee >= 0),
 payment_method text not null check(payment_method in ('pay_at_store','cash_on_delivery')),
 payment_status text not null default 'unpaid' check(payment_status in ('unpaid','paid_at_shop','refunded')),
 order_status text not null default 'new' check(order_status in ('new','accepted','in_progress','ready','out_for_delivery','completed','cancelled')),
 customer_note text, created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
 constraint storefront_delivery_address_check check(delivery_method='store_pickup' or (delivery_method='local_home_delivery' and length(trim(coalesce(delivery_address,'')))>=8))
);
alter table public.storefront_settings enable row level security;
alter table public.storefront_orders enable row level security;
drop policy if exists storefront_settings_public_read on public.storefront_settings;
create policy storefront_settings_public_read on public.storefront_settings for select to anon,authenticated using(public_enabled or public.has_role(shop_id,array['owner','admin']::public.app_role[]));
drop policy if exists storefront_settings_owner_insert on public.storefront_settings;
create policy storefront_settings_owner_insert on public.storefront_settings for insert to authenticated with check(public.has_role(shop_id,array['owner','admin']::public.app_role[]));
drop policy if exists storefront_settings_owner_update on public.storefront_settings;
create policy storefront_settings_owner_update on public.storefront_settings for update to authenticated using(public.has_role(shop_id,array['owner','admin']::public.app_role[])) with check(public.has_role(shop_id,array['owner','admin']::public.app_role[]));
drop policy if exists storefront_orders_public_insert on public.storefront_orders;
create policy storefront_orders_public_insert on public.storefront_orders for insert to anon,authenticated with check(exists(select 1 from public.storefront_settings s where s.shop_id=storefront_orders.shop_id and s.slug=storefront_orders.storefront_slug and s.public_enabled=true and ((storefront_orders.delivery_method='store_pickup' and s.pickup_enabled) or (storefront_orders.delivery_method='local_home_delivery' and s.home_delivery_enabled)) and storefront_orders.delivery_fee=case when storefront_orders.delivery_method='local_home_delivery' then s.delivery_fee else 0 end and storefront_orders.payment_method=any(s.payment_options)));
drop policy if exists storefront_orders_owner_read on public.storefront_orders;
create policy storefront_orders_owner_read on public.storefront_orders for select to authenticated using(public.has_role(shop_id,array['owner','admin','manager']::public.app_role[]));
drop policy if exists storefront_orders_owner_update on public.storefront_orders;
create policy storefront_orders_owner_update on public.storefront_orders for update to authenticated using(public.has_role(shop_id,array['owner','admin']::public.app_role[])) with check(public.has_role(shop_id,array['owner','admin']::public.app_role[]));
grant select on public.storefront_settings to anon,authenticated;
grant insert,update on public.storefront_settings to authenticated;
grant insert on public.storefront_orders to anon,authenticated;
grant select,update on public.storefront_orders to authenticated;
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('storefront-media','storefront-media',true,10485760,array['image/jpeg','image/png','image/webp','image/gif','video/mp4','video/webm'])
on conflict(id) do update set public=true,file_size_limit=10485760,allowed_mime_types=array['image/jpeg','image/png','image/webp','image/gif','video/mp4','video/webm'];
drop policy if exists storefront_media_public_read on storage.objects;
create policy storefront_media_public_read on storage.objects for select to anon,authenticated using(bucket_id='storefront-media');
drop policy if exists storefront_media_owner_insert on storage.objects;
create policy storefront_media_owner_insert on storage.objects for insert to authenticated with check(bucket_id='storefront-media' and array_length(storage.foldername(name),1)>=1 and public.has_role((storage.foldername(name))[1]::uuid,array['owner','admin']::public.app_role[]));
drop policy if exists storefront_media_owner_update on storage.objects;
create policy storefront_media_owner_update on storage.objects for update to authenticated using(bucket_id='storefront-media' and public.has_role((storage.foldername(name))[1]::uuid,array['owner','admin']::public.app_role[])) with check(bucket_id='storefront-media' and public.has_role((storage.foldername(name))[1]::uuid,array['owner','admin']::public.app_role[]));
drop policy if exists storefront_media_owner_delete on storage.objects;
create policy storefront_media_owner_delete on storage.objects for delete to authenticated using(bucket_id='storefront-media' and public.has_role((storage.foldername(name))[1]::uuid,array['owner','admin']::public.app_role[]));
