# Architecture Decision Log

This document records confirmed product and architecture decisions. New decisions should include context, decision, consequences, and date.

## ADR-001 — One application for all plans
**Status:** Accepted

Free, Pro, and Max use one Flutter application and one codebase. Feature availability is entitlement-driven.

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
**Status:** Accepted baseline

- Free: 1 local Organization, 1 Site, 1 active Crop Season, 10 active Workers.
- Pro: 1 Organization, 3 Sites, 5 active Crop Seasons, 100 active Workers.
- Max: 1 Organization, 10 Sites, 15 active Crop Seasons, 500 active Workers.

Historical/archived data is retained and does not count as active where stated.

## ADR-008 — Max unlimited planning interpretation
**Status:** Accepted interpretation; commercial copy should be confirmed

Max supports unlimited planning/schedule items within the limit of 15 active Crop Seasons. It does not currently mean unlimited active Crop Seasons.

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

## ADR-013 — Stage 1 local domain hierarchy: Workspace → Farm → Land → Plot
**Status:** Accepted for Stage 1 — 2026-12-16 (instruction from the project owner)

**Context:** The earlier documents describe `Organization → Site → Plot`, while the project owner's Stage 1 instruction specifies the approved hierarchy `Farm → Land → Plot` and says not to introduce incompatible domain models or artificial Free-plan limits.

**Decision:**
- The local schema uses `Workspace → Farm → Land → Plot`. A Workspace is the local data scope and the local stand-in for the future Organization; it is created automatically on first launch without login.
- "Farm" is the term used for what other documents call a Site/Farm. The Land level sits between Farm and Plot.
- Stage 1 enforces no plan limits (no site, season or worker caps).

**Consequences:** `DATA_MODEL.md`, `SUBSCRIPTION_PLANS.md` and ADR-007 still describe Site-based entities and Free limits. They are intentionally unchanged and must be reconciled by the owner before Stage 2/Stage 7 (open decision below). Mapping Workspace to a cloud Organization is a Stage 4–6 design task.

## ADR-014 — Stage 1 engineering choices
**Status:** Accepted for Stage 1 — 2026-12-16

- **GetX is kept** for routing, bindings and state, as the README already approves it. No second state-management library is added.
- **No use-case layer yet.** Controllers call domain repository contracts directly because Stage 1 has no workflow spanning several repositories. Use cases are introduced when a workflow needs them (for example sync or financial operations). This is a deliberate, documented deviation from the "controllers call use cases" guideline.
- **Soft delete.** Farms (and their land/plots) are marked with `deletedAt` instead of being removed, consistent with the sync and audit direction in `OFFLINE_AND_SYNC.md`. The app offers no restore yet.
- **Localization** uses the GetX translation table (English only in Stage 1) so no code generation is required.
- **Web persistence** uses Drift's WASM/web-worker support through `drift_flutter`; it needs `sqlite3.wasm` and `drift_worker.js` in `web/` (see `DEVELOPMENT.md`). Android is the primary platform.
- **Generated artifacts are not committed:** `*.g.dart` (Drift) and the `android/`/`web/` platform folders are generated locally (`build_runner`, `flutter create`).
- **No cloud code.** No Supabase, Firebase or networking dependency exists in Stage 1.

## Open decisions

- Reconcile Site-based documents and the Free-plan limits in ADR-007 with ADR-013 and the owner's "no artificial Free-plan limitations" instruction.
- Final Android application ID / organisation prefix (Stage 1 documentation uses `com.prasannagro` as a placeholder).
- Subscription prices, billing interval, gateway, taxes, refunds, grace period.
- Final meaning and detailed scope of Pro basic reminders.
- Storage quotas and retention policy.
- Organization invitation and account recovery flows.
- Whether one authenticated member may belong to multiple Organizations.
- Detailed PostgreSQL schema, indexes, RLS policies, conflict policy per entity, and data export/deletion policy.
- Production hosting tier, backup retention, recovery objectives, and cost budget.
- Whether a separate hosted staging environment is justified.
- Web/desktop platform delivery timing.
