# AgroLedger

**Every Farm. Every Record. One Platform.**

AgroLedger is an offline-first farm business management platform for agricultural organizations. It brings farm/site operations, crop seasons, workers, attendance, schedules, expenses, purchases, payments, production, sales, and reporting into one organized workspace, with a staged path toward smart and enterprise agriculture.

## Product principles
- **Offline first:** local data is the primary source of truth. Core workflows remain usable without internet.
- **One app, multiple plans:** Free, Basic, Pro, Max, and Ultra use the same Flutter application and codebase.
- **Organization based:** each agricultural business operates in an isolated Organization workspace containing Sites/Farms, Plots, Crop Seasons, members, workers, and records.
- **Cloud is an upgrade:** Free is local-only. Basic and higher paid plans add authenticated cloud backup/synchronization and authorized multi-device access.
- **Progressive capabilities:** Basic completes the core product; Pro adds advanced management; Max adds smart/automated operations; Ultra adds enterprise capabilities.
- **Secure by design:** membership, role permissions, Organization boundaries, and subscription entitlements are enforced by trusted backend services.
- **Traceable records:** operational and financial records carry ownership, timestamps, versioning, and deletion/audit metadata.
- **Cost-aware architecture:** use relational open standards and managed services selectively; avoid unnecessary paid infrastructure.
- **Consistent visual system:** modern iOS-inspired glassmorphism with a nature-inspired green identity, shared across Android and iOS, without compromising readability or offline operation.

## Core modules
- Organization profile and settings
- Sites/Farms and Plots
- Crop Seasons and crop planning
- Worker records and site assignments
- Attendance and labor cost tracking
- Work schedules, tasks, and reminders
- Expenses, purchases, suppliers, and payments
- Customers, production, and sales
- Reports, dashboard, and notifications
- Subscription, entitlement, and cloud synchronization

## Subscription overview

| Capability | Free | Basic | Pro | Max | Ultra |
|---|---|---|---|---|---|
| Essential farm records | Local/basic | Complete core suite | Included | Included | Included |
| Offline operation | Yes | Yes | Yes | Yes | Yes |
| Cloud backup and sync | — | Yes | Yes | Yes | Yes |
| Advanced planning and analytics | — | — | Yes | Included | Included |
| Biometric, OTG verification, IoT and GPS | — | — | — | Yes | Included |
| AI, enterprise controls, marketplace and supply chain | — | — | — | — | Yes |

Exact prices, numeric quotas, billing intervals, and payment provider are not yet approved. Plan entitlements and limits will be configurable on the backend. See [docs/SUBSCRIPTION_PLANS.md](docs/SUBSCRIPTION_PLANS.md).

## Technology direction
- **Flutter / Dart:** Android-first client and single application codebase.
- **GetX:** presentation state and dependency management.
- **Drift + SQLite:** primary local database for every plan; core screens read from local repositories.
- **Supabase Auth:** Google OAuth sign-in for paid cloud access and authorized app members.
- **Supabase PostgreSQL:** relational, Organization-scoped cloud database with Row Level Security (RLS).
- **Supabase Edge Functions / PostgreSQL functions:** trusted server-side workflows and privileged operations.
- **Supabase Storage:** Organization-private logos, receipts, and supported attachments.
- **Firebase Cloud Messaging (FCM):** push notifications to authorized app users only.

Keep local and remote implementations behind repository/data-source interfaces. See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Cost strategy
- Use the local Supabase CLI stack for development where practical.
- Use Supabase Free for development/controlled evaluation only, accepting quota and inactivity-pause risks.
- Before customers rely on cloud availability, select production hosting with backups and no inactivity pause; validate current pricing and expected usage.
- Keep development and production credentials/data isolated.

## Development roadmap
1. **Basic:** complete the core application, subscription engine, paid activation, cloud backend, and reliable sync.
2. **Pro:** advanced crop planning, productivity, inventory, analytics, and reporting.
3. **Max:** biometric attendance, OTG signature verification, digital payment verification, IoT, GPS, and automation.
4. **Ultra:** enterprise management, AI/predictive analytics, APIs, marketplace, and supply-chain integration.

Each stage builds on the previous stage in the same application. See [docs/ROADMAP.md](docs/ROADMAP.md).

## Documentation
- [Product overview](docs/PRODUCT_OVERVIEW.md)
- [Architecture](docs/ARCHITECTURE.md)
- [Local database](docs/DATABASE.md)
- [Development guide](docs/DEVELOPMENT.md)
- [Data model](docs/DATA_MODEL.md)
- [Subscription plans](docs/SUBSCRIPTION_PLANS.md)
- [Offline and sync design](docs/OFFLINE_AND_SYNC.md)
- [Security and access control](docs/SECURITY_AND_ACCESS.md)
- [Crop planning and schedules](docs/CROP_PLANNING_AND_SCHEDULES.md)
- [UI design system](docs/UI_DESIGN_SYSTEM.md)
- [Dashboard, season, and operations design](docs/DASHBOARD_AND_SEASON_SPEC.md)
- [Party management design](docs/PARTY_MANAGEMENT_SPEC.md)
- [Financial categories and entry design](docs/FINANCIAL_CATEGORIES_SPEC.md)
- [Development roadmap](docs/ROADMAP.md)
- [Development guidelines](docs/DEVELOPMENT_GUIDELINES.md)
- [Architecture decisions](docs/DECISIONS.md)
- [Branding and assets](docs/BRANDING.md)
- [Asset directory](assets/README.md)

## Project status
**Status: Product and architecture requirements baseline, with the first Basic-tier code in progress.** The four-tier delivery sequence and visual design direction are approved product requirements. Application implementation, Supabase schema/RLS, subscription billing, notifications, and deployment environments must be implemented and verified in subsequent stages.

Implementation status is tracked in [docs/IMPLEMENTATION_STATUS.md](docs/IMPLEMENTATION_STATUS.md) using five states: **Planned, Implemented, Tested, Verified, Blocked**. Follow [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md) to generate the platform folders and Drift code and to run `flutter analyze` and `flutter test`.

| Area | State |
|---|---|
| Local Drift/SQLite database, schema v1, migration infrastructure | Implemented |
| Offline startup without login, local workspace | Implemented |
| Farm CRUD (create, list, detail, edit, delete with confirmation) | Implemented |
| Entitlement engine (tiers, plan catalogue, local Free source) | Implemented |
| Land and Plot tables | Schema only |
| Android and Web platform folders | Generated |
| Supabase, Google sign-in, sync, payments, FCM | Not implemented |

## Getting started

See [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md) for setup, build, test and Windows/Android Studio instructions.

## Repository
https://github.com/prasannakrishi/agroledger

## App setup architecture
The approved first-run flow is a guided, offline-first setup wizard for Personal Farm and Organization workspaces. Signup-captured profile fields are reused, never duplicated. The current local setup is Nepal-only, supports categorized multi-select agricultural activities, activity-driven farm configuration, per-entry measurement units, selectable currency (NPR default), optional fiscal year, and multi-select payment methods. Google Maps/GPS field marking and setup-time employee configuration are deferred to a future online/subscription-enabled organization setup. See [App Setup Specification](docs/APP_SETUP_SPEC.md).
