# System Architecture

## 1. Architecture summary

AgroLedger is a Flutter, feature-first application using Clean Architecture boundaries. Sembast is the primary local database. Firebase provides optional cloud identity, synchronization, storage, and trusted backend operations for paid plans.

**Local database remains the primary application data source even when online.** Do not make core screens depend directly on Firestore reads.

## 2. Application layers

- **Presentation:** Flutter screens/widgets and GetX controllers. Controllers coordinate UI state only.
- **Domain:** entities, repository contracts, use cases, validation, and business rules.
- **Data:** local Sembast data sources, remote Firebase data sources, DTOs/mappers, repository implementations, and sync adapters.
- **Core services:** workspace selection, authentication, permissions, subscription entitlements, database, sync queue, notifications, localization, and diagnostics.

Avoid Firebase queries, database implementation details, or substantial business calculations inside GetX controllers.

## 3. Proposed Flutter structure

```text
lib/
  app/
    routes/
    bindings/
    theme/
    translations/
  core/
    auth/
    database/
    organization/
    permissions/
    subscription/
    sync/
    notifications/
    utils/
  data/
    local/
    remote/
    repositories/
    models/
  features/
    dashboard/
    organization/
    sites/
    plots/
    crop_seasons/
    workers/
    attendance/
    schedules/
    expenses/
    purchases/
    payments/
    suppliers/
    customers/
    production/
    sales/
    reports/
    notifications/
    subscription/
    settings/
```

## 4. Local storage

Use Sembast as the only primary local database for the initial release. Do not introduce Drift without an explicit architecture decision. Keep local persistence behind repository/data-source interfaces.

Suggested database name: `agroledger_<environment>.db`.

Workspace isolation key:
- Paid workspace: `environment|userId|organizationId`
- Free workspace: `environment|localOwnerId|organizationId`

The local owner identifier must be generated and stored safely by the app; it is not a cloud authentication UID. Switching accounts or Organizations must switch workspace scope. Logging out must not delete local business data.

## 5. Firebase services

- Firebase Authentication: Google sign-in for paid cloud access and authorized members.
- Cloud Firestore: organization-scoped synchronized records and server-managed metadata.
- Cloud Functions: trusted membership, subscription, limit, invitation, and other privileged business operations.
- Firebase Storage: receipts, organization logos, and supported attachments.
- Firebase Cloud Messaging: push notifications to authorized app users.
- Crashlytics: production crash diagnostics, subject to privacy configuration.

Do not treat Firestore's client offline cache as a replacement for Sembast.

## 6. Suggested backend layout

```text
users/{userId}
organizations/{organizationId}
  profile
  settings
  subscription
  members/{userId}
  sites/{siteId}
  plots/{plotId}
  crop_seasons/{seasonId}
  workers/{workerId}
  attendance/{attendanceId}
  schedules/{scheduleId}
  expenses/{expenseId}
  purchases/{purchaseId}
  payments/{paymentId}
  suppliers/{supplierId}
  customers/{customerId}
  production/{productionId}
  sales/{saleId}
  notifications/{notificationId}
  audit_logs/{logId}

subscription_plans/{planId}
google_account_organizations/{googleUid}
subscription_payments/{paymentId}
platform_admins/{userId}
```

This is a logical starting structure, not a deployed schema. Validate query patterns, indexes, costs, and Security Rules before production.

## 7. Environments

Keep development, staging (if introduced), and production Firebase projects/configuration separate. Never commit service-account private keys, admin credentials, signing secrets, or local environment files. Environment selection must be explicit and testable.

## 8. Reliability

Use stable record IDs, idempotent sync operation IDs, record versions, retry/backoff, conflict states, server timestamps for authoritative cloud events, and observable sync diagnostics. See [OFFLINE_AND_SYNC.md](OFFLINE_AND_SYNC.md).
