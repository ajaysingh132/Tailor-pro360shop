alter table public.storefront_orders
  add column if not exists measurement_data jsonb;

comment on column public.storefront_orders.measurement_data is
  'Optional customer-submitted garment measurements for public storefront order requests; values include garment, unit, measurements and note.';
