-- Per-shop branding for public storefronts and branded print receipts.
-- shops.logo_url already stores the authenticated shop logo; this mirrors it
-- onto the public storefront settings row when one exists.
alter table public.storefront_settings
  add column if not exists logo_url text;

comment on column public.storefront_settings.logo_url is
  'Public URL of this shop own brand logo; populated by shop owner/admin.';
