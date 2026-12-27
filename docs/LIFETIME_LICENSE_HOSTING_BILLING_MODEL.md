# EKANT TAILOR PRO 360 — Lifetime License Hosting & Billing Model

Status: Architecture decision approved; implementation pending.

## Decision
Every licensed customer may choose either:
1. Customer-managed infrastructure: the customer owns and pays the provider accounts for their dedicated Supabase project, domain, and any optional services.
2. GBSBFORYOU-managed infrastructure: GBSBFORYOU provisions and manages a dedicated Supabase project and agreed hosting/services, then invoices the customer for an annual operations/management fee.

The customer may change the billing-management choice later, subject to a planned migration and written cost/continuity agreement.

## License and ownership
- Lifetime license grants ongoing use of the licensed software version/product under the license terms.
- GBSBFORYOU retains source-code and intellectual-property ownership.
- Hosting, database, domain, backup, support, upgrades, SMS/WhatsApp, payment gateway, and other third-party services are not included automatically in the one-time license fee.
- Annual operations fees, if chosen, pay for infrastructure and management services only; they are not a recurring software license fee.
- Any price, included quota, support SLA, backup retention, and excess-usage charges must be disclosed before sale. No price is fixed by this decision.

## Isolation model
- One customer/business = one dedicated Supabase project and storage namespace.
- Customer data, authentication users, files, backups, and secrets must not be shared across customer projects.
- Shared source code and release pipeline are centrally maintained by GBSBFORYOU.
- Customer-managed and GBSBFORYOU-managed projects use the same versioned schema migrations.
- Never embed Supabase service-role keys in browser/PWA code. Client configuration may contain only the project URL and anon/publishable key; enforce RLS and least privilege.

## Required control plane before commercial onboarding
A separate GBSBFORYOU license/control registry is required. It must track:
- license ID, customer/business identity, license status, issue date, and product version;
- billing-management choice (customer-managed / GBSBFORYOU-managed);
- dedicated project reference and deployment URL (store secrets outside the registry);
- operational plan: hosting owner, annual service fee, billing dates, included quotas, backup policy, support scope;
- migration and offboarding status.

The current operational app database must not be treated as the long-term central license registry.

## Provisioning and operations
1. Issue and record the lifetime license.
2. Obtain the customer's explicit infrastructure-management choice and acceptance of the cost schedule.
3. Provision a dedicated Supabase project in the appropriate region; create a separate deployment/configuration for that customer.
4. Apply versioned migrations and configure Auth redirect URLs, RLS, storage policies, backups, and monitoring.
5. Run isolation, login, restore, and end-to-end order tests before go-live.
6. For releases, test migrations against a staging tenant, then roll out tenant-by-tenant with backups and rollback procedures.
7. For a change in billing-management choice, transfer project ownership/billing where provider-supported, or provision a new project and perform a verified export/import. Do not promise a one-click switch.

## Important constraints
- Dedicated Supabase Pro pricing and provider terms can change. Quote actual provider prices at the time of onboarding; do not hard-code estimates as guaranteed rates.
- Customer-managed mode requires the customer to maintain provider billing and account access.
- GBSBFORYOU-managed mode requires a written annual operations agreement and transparent renewal, late-payment, suspension, backup, and data-export terms.
- Never disable access or delete customer data merely because an invoice is overdue. Follow the contract, provide notice, and preserve a defined data-export window.
- Do not enable payment collection or automatic renewals until a payment provider and compliant invoicing workflow are configured.

## Rollout status
This document records the approved business/technical decision only. It does not provision projects, move the existing Ekant Tailor database, activate billing, or create a payment gateway. The existing production project remains unchanged until a separately tested migration is approved.
