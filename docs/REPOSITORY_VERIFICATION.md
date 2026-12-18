# TAILORPRO 360 — Repository Consolidation & Verification

**Verification date:** 2026-12-18  
**Canonical repository:** https://github.com/ajaysingh132/Tailor-pro360shop  
**Legacy source repository:** https://github.com/ajaysingh132/tailorpro360

## Consolidation performed
- The canonical application remains the newer `Tailor-pro360shop` implementation. Its existing Supabase integration, PWA shell, GitHub Pages workflow, and email confirmation redirect were preserved.
- The complete backend API specification from the original `tailorpro360` repository is included at `docs/BACKEND_API_SPECIFICATION.md`.
- The original prototype `index.html` is retained at `archive/legacy-prototype/index.html` for traceability. It does not replace the current application entry point.
- The canonical root `index.html` remains the deployed application entry point.

## Repository-level checks
- Confirmed both source repositories are accessible under the same GitHub owner.
- Confirmed the canonical repository contains the current application, PWA manifest, service worker, icon, license, README, and Pages workflow.
- Confirmed the current application includes an explicit GitHub Pages email confirmation redirect.
- GitHub Actions is configured to validate the application JavaScript and publish the repository through GitHub Pages.

## Important verification boundary
This consolidation is a source/repository verification, not certification that every ERP workflow is production-ready. The API specification is a design contract; it does not prove that all listed API endpoints have been implemented. The current application README lists the MVP scope and outstanding modules.

The application still requires:
1. A successful GitHub Actions deployment and live-site smoke test.
2. Supabase Auth Site URL and Redirect URLs configured for the canonical Pages URL.
3. A fresh email-confirmation test after any current rate limit expires.
4. End-to-end testing against the actual Supabase schema, RPC signatures, and RLS policies.
5. Security review and functional tests before production business use.

Do not put Supabase service-role keys or user passwords in this repository. Only a publishable browser key may be used client-side.
