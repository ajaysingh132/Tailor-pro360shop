-- TAILORPRO 360: Premium entitlement foundation
-- Applied to Supabase project TAILORPRO-360 on 2026-12-19.
-- Prices are intentionally omitted; plan pricing is not finalized.
-- Client roles can read plans and their own shop's subscription/status only.
-- No client-side INSERT/UPDATE/DELETE policies are granted on entitlement tables.
-- Subscription activation must be performed by a trusted payment webhook or authorized admin backend.

begin;

create table if not exists public.plan_catalog (
  plan_code text primary key check (plan_code in ('starter','professional','factory','enterprise')),
  display_name text not null,
  description text,
  features jsonb not null default '{}'::jsonb,
  is_listed boolean not null default true,
  created_at timestamptz not null default now()
);

insert into public.plan_catalog (plan_code, display_name, description, features)
values
 ('starter','Starter','छोटी टेलरिंग शॉप के लिए मूल सुविधाएँ','{"shop_users":1,"shop_management":true,"factory_workflow":false}'::jsonb),
 ('professional','Professional','बड़ी दुकान और बुटीक के लिए विस्तारित सुविधाएँ','{"shop_users":3,"shop_management":true,"factory_workflow":"limited"}'::jsonb),
 ('factory','Factory','गारमेंट उत्पादन इकाई के लिए उत्पादन सुविधाएँ','{"shop_users":10,"shop_management":true,"factory_workflow":true}'::jsonb),
 ('enterprise','Enterprise','बड़ी उत्पादन इकाइयों के लिए विस्तारित व्यवस्था','{"shop_users":null,"shop_management":true,"factory_workflow":true}'::jsonb)
on conflict (plan_code) do nothing;

create table if not exists public.shop_subscriptions (
  id uuid primary key default gen_random_uuid(),
  shop_id uuid not null references public.shops(id) on delete cascade,
  plan_code text not null references public.plan_catalog(plan_code),
  status text not null default 'pending' check (status in ('pending','trial','active','past_due','cancelled','expired')),
  billing_cycle text not null default 'monthly' check (billing_cycle in ('monthly','annual')),
  starts_at timestamptz,
  ends_at timestamptz,
  provider text,
  provider_reference text,
  activated_by uuid references auth.users(id) on delete set null,
  activation_note text,
  created_at timestamptz not null default now(),
  constraint shop_subscription_dates_check check (ends_at is null or starts_at is null or ends_at > starts_at)
);

create index if not exists shop_subscriptions_shop_created_idx
  on public.shop_subscriptions(shop_id, created_at desc);
create index if not exists shop_subscriptions_status_end_idx
  on public.shop_subscriptions(status, ends_at);

create table if not exists public.business_verifications (
  id uuid primary key default gen_random_uuid(),
  shop_id uuid not null references public.shops(id) on delete cascade,
  registration_type text not null default 'unregistered' check (registration_type in ('unregistered','proprietorship','partnership','llp','company','cooperative','other')),
  legal_business_name text,
  business_registration_number text,
  contact_mobile text,
  mobile_verified_at timestamptz,
  gst_applicable boolean not null default false,
  gstin text,
  gstin_verified_at timestamptz,
  verification_status text not null default 'unverified' check (verification_status in ('unverified','pending','verified','rejected')),
  verification_note text,
  verified_by uuid references auth.users(id) on delete set null,
  verified_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (shop_id)
);

create index if not exists business_verifications_status_idx
  on public.business_verifications(verification_status);

alter table public.plan_catalog enable row level security;
alter table public.shop_subscriptions enable row level security;
alter table public.business_verifications enable row level security;

revoke all privileges on table public.plan_catalog, public.shop_subscriptions, public.business_verifications from anon, authenticated;
grant select on table public.plan_catalog, public.shop_subscriptions, public.business_verifications to authenticated;

drop policy if exists plan_catalog_read_listed on public.plan_catalog;
create policy plan_catalog_read_listed
  on public.plan_catalog for select to authenticated
  using (is_listed = true);

drop policy if exists shop_subscriptions_read_member on public.shop_subscriptions;
create policy shop_subscriptions_read_member
  on public.shop_subscriptions for select to authenticated
  using (public.has_role(shop_id));

drop policy if exists business_verifications_read_owner_admin on public.business_verifications;
create policy business_verifications_read_owner_admin
  on public.business_verifications for select to authenticated
  using (public.has_role(shop_id, array['owner','admin']::public.app_role[]));

commit;
