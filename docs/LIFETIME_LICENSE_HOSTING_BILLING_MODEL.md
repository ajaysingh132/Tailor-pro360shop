# EKANT TAILOR PRO 360 — License, Subscription, Hosting & Billing Model

Status: Commercial architecture approved; implementation pending. No plan prices or payment gateway are active.

## 1. Two software access models
Every customer may choose one of these licensing models:

### A. Lifetime License
- One-time software license fee.
- Ongoing use rights under the license terms; GBSBFORYOU retains source-code and intellectual-property ownership.
- Hosting, database, domain, backup, support, upgrades, SMS/WhatsApp, payment gateway, and other third-party services are not automatically included.
- Infrastructure and optional operations services are billed separately according to the customer's selected service arrangement.

### B. Monthly Subscription
- Recurring monthly fee for continued access to the subscribed software plan and the features included in that plan.
- Access remains active while the subscription is paid and in good standing, subject to clear notice, grace-period, suspension, cancellation, and data-export terms.
- GBSBFORYOU retains source-code and intellectual-property ownership.
- The monthly software subscription must clearly state whether hosting, backups, support, updates, and usage quotas are included or charged separately.
- A customer may later convert to Lifetime License by paying the then-current one-time license price. Define any credit for prior subscription payments in the published commercial terms; do not assume or promise a credit unless explicitly approved.
- If the customer cancels, provide a defined data-export window and explain what happens to hosting and stored data. Do not delete data without notice and a documented retention/export policy.

## 2. Independent infrastructure payment choices
Both licensing models can be paired with either infrastructure arrangement. These are separate decisions, not competing license types.

1. Customer-managed infrastructure: customer owns and pays the provider accounts for their dedicated Supabase project, domain, and optional third-party services directly.
2. GBSBFORYOU-managed infrastructure: GBSBFORYOU provisions and manages the dedicated project and agreed services, then invoices the customer under a clearly disclosed annual or monthly operations charge.

The customer may choose or change the infrastructure payer arrangement, subject to a planned migration/ownership transfer and written cost/continuity agreement. Do not imply a one-click switch.

## 3. Customer choice matrix
| Software access | Customer pays providers directly | GBSBFORYOU manages and bills |
|---|---|---|
| Lifetime License | One-time license + customer's provider bills | One-time license + disclosed operations charge |
| Monthly Subscription | Monthly software plan + customer's provider bills | Monthly software plan + disclosed hosting/operations inclusions or separate charge |

The order form must record both selections independently:
- license_model: lifetime or monthly
- infrastructure_billing: customer_managed or gbsbforyou_managed

## 4. Plan catalog and entitlements
The central plan catalog should support configurable plans such as Starter, Professional, Factory, and Enterprise. Earlier indicative monthly prices (₹199 / ₹399 / ₹999 / ₹1,999+) were planning examples only, not approved published prices. Set prices, tax treatment, included users/storage/transactions, feature limits, support scope, and overage charges only after a cost and market review.

The catalog must distinguish:
- plan name and billing interval;
- features and usage quotas;
- monthly subscription price and one-time lifetime price;
- whether hosting, backup, updates, and support are included;
- effective dates, status, and grandfathered terms.

Premium modules should be activated only through server-validated entitlements. Hiding a button in the browser is not sufficient access control.

## 5. Isolation and ownership model
- One customer/business = one dedicated Supabase project and storage namespace, per the current approved architecture choice.
- Customer data, authentication users, files, backups, and secrets must not be shared across customer projects.
- Shared source code and release pipeline are centrally maintained by GBSBFORYOU.
- Customer-managed and GBSBFORYOU-managed projects use the same versioned schema migrations.
- Never embed Supabase service-role keys in browser/PWA code. Client configuration may contain only the project URL and anon/publishable key; enforce RLS and least privilege.

## 6. Required GBSBFORYOU central control plane
A separate central license/subscription registry is required. It should track:
- customer/business identity, license/subscription ID, status, issue/start date, renewal date, and product version;
- license_model and infrastructure_billing as separate fields;
- selected plan, price snapshot, billing interval, invoice/payment references, grace period, cancellation and conversion history;
- dedicated project reference and deployment URL (never store service-role keys in this registry);
- hosting owner, service fee, billing dates, included quotas, backup policy, support scope;
- migration, suspension, export, and offboarding status.

Keep payment secrets and provider credentials in a secure server-side secret store, not in client code or ordinary registry rows.

## 7. Provisioning and operations
1. Create a customer record and capture both independent choices: license model and infrastructure billing.
2. Present the applicable plan/one-time fee and a transparent schedule of all recurring infrastructure and optional service costs.
3. Record acceptance of license, subscription (if applicable), privacy, data-export, backup, support, and cancellation terms.
4. Provision a dedicated Supabase project and customer-specific deployment/configuration.
5. Apply versioned migrations; configure Auth redirect URLs, RLS, storage policies, backups, monitoring, and least-privilege access.
6. Run isolation, login, restore, and end-to-end order tests before go-live.
7. For releases, test migrations against staging, then roll out tenant-by-tenant with backups and rollback procedures.
8. For billing arrangement changes, transfer provider ownership/billing where supported, or provision a new project and perform a verified export/import.
9. For monthly subscription renewal failure, use disclosed reminders and grace period; preserve data and a defined export window. Do not silently erase records or lock a customer out without the agreed process.

## 8. Pricing and compliance constraints
- Provider prices and terms can change. Quote actual provider prices at onboarding; do not hard-code estimates as guaranteed rates.
- Customer-managed mode requires the customer to maintain provider billing and account access.
- GBSBFORYOU-managed mode requires a written operations agreement and transparent charges, renewal, late-payment, suspension, backup, and data-export terms.
- Do not activate payment collection, recurring auto-debit, or automatic renewals until a payment provider and compliant invoicing workflow are configured.
- GST and statutory invoice features remain gated on real registration and appropriate verification; do not imply that the app itself grants tax compliance.

## 9. Rollout status
This document records the approved business/technical decision only. It does not provision projects, move the existing Ekant Tailor database, activate subscription billing, issue licenses, or create a payment gateway. The existing production project remains unchanged until a separately tested migration is approved.
