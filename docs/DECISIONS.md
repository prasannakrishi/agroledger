# Architecture Decision Log

This document records confirmed product and architecture decisions. New decisions should include context, decision, consequences, and date.

## ADR-001 — One application for all plans
**Status:** Accepted (scope clarified by ADR-013)

Free, Basic, Pro, Max, and Ultra use one Flutter application and one codebase. Feature availability is entitlement-driven.

## ADR-002 — Offline-first local database
**Status:** Superseded by ADR-011

The initial Sembast choice is replaced by Drift + SQLite. Local reads and writes remain the normal application path for all plans. The local database is not a cloud cache; it is the primary operational database on each device.

## ADR-003 — Free use without login
**Status:** Accepted

Free users can use the app locally without account login. Cloud backup/sync and multi-device access are paid-plan capabilities.

## ADR-004 — Organization-level subscription
**Status:** Accepted

A subscription belongs to an Organization, not to an individual staff member. Google authentication and paid entitlement are separate checks.

## ADR-005 — Organization and member identity
**Status:** Accepted with implementation details to validate

Each Organization has one designated owner Google identity. Multiple authorized app users may be members of that Organization using their own authenticated identities. Worker records do not require login accounts.

## ADR-006 — Worker records
**Status:** Accepted

Workers are Organization-scoped records and can be assigned to multiple Sites. Only active workers count against the active-worker plan limit.

## ADR-007 — Initial plan limits
**Status:** Superseded by ADR-013; historical proposal only

The earlier Free/Pro/Max numeric limits below are not current approved entitlements. Do not implement or market them as active quotas:

- Free: 1 local Organization, 1 Site, 1 active Crop Season, 10 active Workers.
- Pro: 1 Organization, 3 Sites, 5 active Crop Seasons, 100 active Workers.
- Max: 1 Organization, 10 Sites, 15 active Crop Seasons, 500 active Workers.

Current Basic/Pro/Max/Ultra quotas remain unapproved and must be configurable in backend data when approved. Historical/archived data retention remains required.

## ADR-008 — Max unlimited planning interpretation
**Status:** Superseded by ADR-013 pending approved quotas

The former interpretation of unlimited planning/schedule items within 15 active Crop Seasons is historical only. Do not hardcode the 15-season quota or describe it as an approved current limit. Current plan quotas and counting rules remain open.

## ADR-009 — Backend-enforced tenant security
**Status:** Accepted; implementation target updated by ADR-011

Organization membership, role permissions, subscription entitlements, and plan limits must be enforced by PostgreSQL RLS, database constraints/functions, and trusted Supabase Edge Functions where required. Client-only checks are insufficient.

## ADR-010 — Worker notification channel
**Status:** Accepted constraint

FCM targets authorized app users. Workers without app accounts require a separately integrated external channel such as SMS; this may incur additional cost.

## ADR-011 — Drift + SQLite local database and Supabase cloud backend
**Status:** Accepted — 2026-12-15

**Context:** AgroLedger has relational farm, worker, crop-season, attendance, purchasing, payment, production, and sales data. It must work fully offline and support paid multi-device synchronization. The initial Sembast + Firebase proposal was reconsidered before application implementation.

**Decision:**
- Drift + SQLite is the only primary local business-data database for all plans.
- Supabase Auth provides Google OAuth authentication for paid cloud access.
- Supabase PostgreSQL is the shared cloud database.
- PostgreSQL RLS, constraints, transactions, and trusted functions/Edge Functions enforce tenant security and privileged business rules.
- Supabase Storage handles private files and attachments.
- FCM remains the push-notification provider for authorized app users only.
- Firebase Auth and Firestore are not part of the approved stack.

**Consequences:** Local and cloud schemas require separate migrations. Repository interfaces must isolate Drift and Supabase. Cloud writes must be safe to retry and tenant-scoped. RLS and database security tests are mandatory before production.

## ADR-012 — Lowest total operating cost is the primary technology priority
**Status:** Accepted — 2026-12-15

**Context:** The architecture should minimize recurring infrastructure and operational cost without compromising offline operation, tenant isolation, financial integrity, or reasonable production reliability.

**Decision:**
- Prefer local development with Supabase CLI and avoid always-on hosted environments until needed.
- Use the Supabase Free tier for development and controlled evaluation only, with its limits and inactivity-pause risk understood.
- Before public/paid cloud launch, choose a production tier with suitable availability and backups; do not rely on a pausable free project for customer-critical service.
- Avoid unnecessary services, duplicate environments, excessive polling, oversized uploads, and premature third-party integrations.
- Measure actual database, compute, storage, egress, backup, and messaging usage before selecting or changing paid infrastructure.
- Keep the backend provider behind repository/data-source boundaries to preserve future migration options.

**Consequences:** Lowest cost does not mean selecting the free tier regardless of reliability. Production budget and backup/restore objectives must be confirmed before launch.

## Open decisions

- Subscription prices, billing interval, gateway, taxes, refunds, grace period.
- Final meaning and detailed scope of Pro basic reminders.
- Storage quotas and retention policy.
- Organization invitation and account recovery flows.
- Whether one authenticated member may belong to multiple Organizations.
- Detailed PostgreSQL schema, indexes, RLS policies, conflict policy per entity, and data export/deletion policy.
- Production hosting tier, backup retention, recovery objectives, and cost budget.
- Whether a separate hosted staging environment is justified.
- Web/desktop platform delivery timing.


## ADR-013 — Four-tier subscription development sequence
**Status:** Accepted — 2026-12-16

**Context:** The product needs staged delivery so the core farm-management application is completed before advanced automation and enterprise capabilities are built.

**Decision:**
- Keep a Free local-only edition without mandatory login.
- Deliver paid tiers in this order: Basic, Pro, Max, Ultra.
- Basic completes essential farm/business modules, subscription foundation, and authenticated cloud backup/sync.
- Pro adds advanced planning, analytics, inventory, productivity, schedules, and reporting.
- Max adds biometric/face-scan attendance, USB OTG signature-pad verification, digital payment verification, IoT, GPS, and supported operational automation.
- Ultra adds enterprise multi-organization management, AI/predictive analytics, APIs, marketplace, and supply-chain integration.
- Use one application and one codebase. Higher paid tiers include lower paid-tier capabilities.
- Implement subscription entitlements, feature flags, and configurable quotas in backend data. Do not hardcode unapproved prices or limits.
- Complete and verify each tier before starting the next tier's feature expansion.

**Consequences:**
- Subscription and entitlement schema must support all four paid tiers from the Basic stage.
- Basic must be independently useful and stable without speculative Pro/Max/Ultra implementation.
- Exact prices, quotas, payment provider, biometric policy, hardware support, AI provider, and enterprise details remain open until approved.
- Documentation and tests must be updated with each tier release.

## ADR-014 — Guided Nepal-first offline App Setup
**Status:** Accepted — 2026-12-16

**Context:** The first-run experience must be simple for individual farmers and agricultural organizations, work fully offline, avoid repeating signup information, and collect only configuration needed by the current local application.

**Decision:**
- Use a guided multi-step setup wizard after successful signup, supporting Personal Farm and Organization workspace types.
- Reuse all applicable information already captured by signup. Do not ask for the same owner, mobile, organization registration, or profile fields again.
- Country is fixed to Nepal (NP) in the current local setup. Address selection follows Nepal's Province → District → Municipality/Rural Municipality → Ward hierarchy.
- Agricultural activity types are shown in categorized groups and support multi-select. Selected activities drive the configuration fields shown in the following farm-configuration step.
- Current local setup includes farm/location address, total area, relevant farm/field configuration, and per-entry measurement units.
- Do not include Google Maps, GPS coordinates, polygon field marking, employee count, or employee category breakdown in the current local setup. These are deferred to a future online/subscription-enabled organization setup.
- Currency remains selectable, with NPR as the default. Fiscal-year start/end is optional. Payment methods support multi-select.
- Do not include financial tracking mode or tax tracking setup fields.
- Nepali date and time formats are the initial defaults. Number formatting is derived automatically from the selected language; there is no separate number-format field.
- Land, weight, and volume units are selected with each measurement entry rather than imposed as global defaults.
- Setup drafts and completion state are persisted locally. The wizard must resume after app restart and must not require network access or cloud authentication.

**Consequences:**
- Implement setup as a reusable feature/module with modular form fields, category-driven activity configuration, local progress persistence, and versioned configuration data.
- Keep deferred map and employee setup extensible but hidden from the current local wizard.
- Do not delete existing worker-management or attendance product modules merely because employee headcount configuration is deferred; this decision only excludes employee setup fields from the current onboarding flow.
- Update this ADR and APP_SETUP_SPEC.md if the approved setup requirements change.
