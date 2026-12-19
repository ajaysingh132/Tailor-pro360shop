# TAILORPRO 360 — Technical Audit
Date: 2026-12-19
Repository: ajaysingh132/Tailor-pro360shop
Supabase project: TAILORPRO-360 (Mumbai, ap-south-1)

## Verified status
- Latest GitHub Pages workflow run for commit e7566b5db67128346e15b4555aa572fedb0c7bf9 completed successfully.
- Supabase project status: ACTIVE_HEALTHY; PostgreSQL 17.
- Public schema: 23 tables; RLS is enabled on all 23.
- Six migrations are recorded through tailorpro_phase4_jobcards_qc.
- Existing database areas include shops/members, customers/measurements/orders/payments, inventory, workers/attendance/work logs/pay, expenses, shop settings, invoices/challans, job cards/job events and QC inspections.
- Current frontend includes login/signup, shop registration, dashboard, customers/measurements, orders, payments, inventory, workforce and expenses/cashflow.
- Current frontend does not yet expose Premium subscriptions, payment activation, mobile OTP/business verification, factory job-card/QC workflows, GST invoice creation or delivery challan creation.
- Factory type can be selected at onboarding, but selection alone does not provide factory workflow screens.

## Security observations
- RLS is enabled across all public tables.
- public.doc_counters has no direct RLS policy. This appears intentional: next_doc_no is a SECURITY DEFINER helper with no EXECUTE privilege for anon or authenticated. Do not add a broad policy without redesigning document numbering.
- Supabase security checks report eight SECURITY DEFINER functions executable by authenticated users: advance_stage, create_challan, create_invoice, create_job_card, create_qc, create_shop, has_role and log_job_stage. Their definitions were reviewed at a high level; they contain membership/role checks and use an empty search_path. They still require a function-by-function authorization and negative-test review before commercial launch. Do not blanket-convert them to SECURITY INVOKER because several rely on controlled access to tables without direct write policies.
- Supabase Auth leaked-password protection is currently disabled.
- No Premium entitlement or verified-business gating is currently enforced in the frontend or database.

## Recommended implementation order
1. Preserve current app and data; do not create a second Supabase project.
2. Complete a function-by-function security review and test cross-shop isolation.
3. Design shop-scoped plans/subscriptions and business-verification records. Do not permit client-side Premium activation.
4. Add server-enforced Premium checks to operational write paths only after a safe development/test allowance is defined.
5. Add factory workflow screens for job cards, stage logs and QC; connect invoice/challan screens only after verification gates exist.
6. Run end-to-end tests with two separate test shops and verify backup/restore before accepting live customer data.

## Cost discipline
- No paid plan upgrade, payment gateway, or new recurring service was purchased or enabled during this audit.
- Continue development/testing on the current setup; move to paid infrastructure only before live commercial operations and after the expected usage is known.
