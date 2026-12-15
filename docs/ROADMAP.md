# Development Roadmap

This roadmap is staged to establish data isolation, offline behavior, and entitlement foundations before expanding business modules.

## Stage 0 — Repository and product baseline
- [x] Create project repository.
- [x] Record product, architecture, data, subscription, and security baseline.
- [ ] Add approved logo assets and final brand exports.
- [ ] Confirm final plan pricing, billing, and privacy policies.

## Stage 1 — Flutter foundation
- [ ] Create Flutter application and environment configuration.
- [ ] Configure GetX routing, bindings, theme, and localization.
- [ ] Establish Clean Architecture and feature-first folder conventions.
- [ ] Configure Sembast database, migrations, and workspace scope.
- [ ] Add unit-test and static-analysis baseline.

## Stage 2 — Local Organization and farm structure
- [ ] Free local Organization creation without login.
- [ ] Organization profile and settings.
- [ ] Sites/Farms and Plots.
- [ ] Crop Seasons and lifecycle.
- [ ] Workspace switching and local data isolation.

## Stage 3 — Core farm operations
- [ ] Worker records and multi-Site assignments.
- [ ] Wage settings and attendance.
- [ ] Expenses and expense categories.
- [ ] Purchases, suppliers, payments, and outstanding balances.
- [ ] Customers, production, and sales.

## Stage 4 — Identity and organization membership
- [ ] Google sign-in for paid cloud access.
- [ ] Designated Organization owner identity mapping.
- [ ] Member invitation/authorization workflow.
- [ ] Role and capability permissions.
- [ ] Secure account and Organization switching.

## Stage 5 — Cloud backend and security
- [ ] Firestore schema and indexes.
- [ ] Security Rules and Cloud Functions.
- [ ] Organization tenant isolation tests.
- [ ] Subscription entitlement validation.
- [ ] Storage access and upload validation.

## Stage 6 — Offline sync engine
- [ ] Sync queue and idempotent operation IDs.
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
- [ ] Max targeted push notifications to app users.
- [ ] Optional worker messaging integration assessment.

## Stage 10 — Release readiness
- [ ] Offline, sync, conflict, and recovery test suite.
- [ ] Security and privacy review.
- [ ] Performance and database migration verification.
- [ ] Backup/restore and data export verification.
- [ ] Store assets, release signing, monitoring, and support process.

Stages may overlap after their dependencies are stable. Do not mark a stage complete without implementation evidence and tests.
