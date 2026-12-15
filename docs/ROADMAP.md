# Development Roadmap

This roadmap establishes data isolation, local-first behavior, and entitlement foundations before expanding business modules. The approved implementation stack is Flutter + GetX + Drift/SQLite + Supabase/PostgreSQL, with FCM isolated for app-user push notifications.

Legend: `[x]` done and verified · `[~]` implemented in code but not yet verified by build/analyze/test · `[ ]` not started.

## Stage 0 — Repository and product baseline
- [x] Create project repository.
- [x] Record product, architecture, data, subscription, and security baseline.
- [ ] Add approved logo assets and final brand exports.
- [ ] Confirm final plan pricing, billing, and privacy policies.

## Stage 1 — Flutter foundation
- [~] Create Flutter application and environment configuration. (`pubspec.yaml`, `lib/`, `AppConfig`; Android/Web folders are generated locally with `flutter create`.)
- [~] Configure GetX routing, bindings, theme, and localization. (English translation table; Nepali not yet added.)
- [~] Establish Clean Architecture and feature-first folder conventions.
- [~] Configure Drift/SQLite database, generated code, schema versioning, migrations, and workspace scope. (Schema v1 and migration-step infrastructure; no upgrade has been exercised yet because there is only one version.)
- [~] Add unit-test and static-analysis baseline. (Tests written; none have been run.)
- [ ] Run and record `flutter analyze`, `flutter test`, Web build and Android debug build results.
- [ ] Add approved logo assets (not yet available, so no logo is integrated).

## Stage 2 — Local Organization and farm structure
- [ ] Free local Organization creation without login.
- [ ] Organization profile and settings.
- [ ] Sites/Farms and Plots.
- [ ] Crop Seasons and lifecycle.
- [ ] Workspace switching and local data isolation.
- [ ] Verify local database backup/export and device data protection approach.

## Stage 3 — Core farm operations
- [ ] Worker records and multi-Site assignments.
- [ ] Wage settings and attendance.
- [ ] Expenses and expense categories.
- [ ] Purchases, suppliers, payments, and outstanding balances.
- [ ] Customers, production, and sales.

## Stage 4 — Supabase identity and Organization membership
- [ ] Configure Supabase Auth Google OAuth and Flutter deep-link return flow.
- [ ] Designated Organization owner identity mapping.
- [ ] Member invitation/authorization workflow.
- [ ] Role and capability permissions.
- [ ] Secure account and Organization switching.

## Stage 5 — PostgreSQL cloud backend and security
- [ ] Create version-controlled PostgreSQL schema and migrations.
- [ ] Add relational constraints, indexes, and transactional database functions.
- [ ] Enable RLS and least-privilege grants on all tenant-owned tables.
- [ ] Implement Organization membership and tenant isolation policies.
- [ ] Implement trusted subscription entitlement checks and Edge Functions where required.
- [ ] Configure private Supabase Storage buckets and access policies.
- [ ] Add automated cross-Organization and role-based security tests.

## Stage 6 — Offline sync engine
- [ ] Drift sync queue with atomic local record + queue transactions.
- [ ] Idempotent operation IDs and stable client-generated UUIDs.
- [ ] Retry/backoff and observability.
- [ ] Versioning and conflict resolution.
- [ ] Soft delete/tombstone handling.
- [ ] Multi-device restore and account-switch tests.

## Stage 7 — Plans and billing
- [ ] Backend-configurable Free/Pro/Max entitlements.
- [ ] Subscription purchase and payment reconciliation.
- [ ] Expiry, grace-period, downgrade, and upgrade behavior.
- [ ] Limit enforcement without deleting historical data.

## Stage 8 — Crop planning and schedules
- [ ] Structured crop plans and budget/production targets.
- [ ] Schedule creation and assignment.
- [ ] Actual work and attendance linkage.
- [ ] Basic and advanced reminders.

## Stage 9 — Reports and notifications
- [ ] Operational and financial dashboards.
- [ ] Site, Crop Season, worker, and period reports.
- [ ] FCM registration and Max targeted push notifications to app users.
- [ ] Optional worker messaging integration assessment.

## Stage 10 — Release readiness
- [ ] Offline, sync, conflict, and recovery test suite.
- [ ] Security and privacy review.
- [ ] Performance and Drift/PostgreSQL migration verification.
- [ ] Backup/restore and data export verification.
- [ ] Confirm production hosting tier, backup retention, usage alerts, and cost budget.
- [ ] Store assets, release signing, monitoring, and support process.

Stages may overlap after their dependencies are stable. Do not mark a stage complete without implementation evidence and tests.
