-- Harden public storefront order submissions: visitors may only create new, unpaid requests.
drop policy if exists storefront_orders_public_insert on public.storefront_orders;
create policy storefront_orders_public_insert on public.storefront_orders
for insert to anon, authenticated
with check (
  order_status = 'new'
  and payment_status = 'unpaid'
  and quoted_amount is null
  and exists (
    select 1 from public.storefront_settings s
    where s.shop_id = storefront_orders.shop_id
      and s.slug = storefront_orders.storefront_slug
      and s.public_enabled = true
      and (
        (storefront_orders.delivery_method = 'store_pickup' and s.pickup_enabled and storefront_orders.delivery_fee = 0)
        or
        (storefront_orders.delivery_method = 'local_home_delivery'
          and s.home_delivery_enabled
          and storefront_orders.delivery_fee = s.delivery_fee
          and length(trim(coalesce(s.service_area,''))) > 0)
      )
      and storefront_orders.payment_method = any(s.payment_options)
  )
);
