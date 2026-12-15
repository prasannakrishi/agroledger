# AgroLedger

**Every Farm. Every Record. One Platform.**

AgroLedger is an offline-first farm business management platform for agricultural organizations. It brings farm/site operations, crop seasons, workers, attendance, schedules, expenses, purchases, payments, production, sales, and reporting into one organized workspace.

## Product principles

- **Offline first:** local data is the primary source of truth. Core workflows must remain usable without an internet connection.
- **One app, multiple plans:** Free, Pro, and Max use the same Flutter application and codebase.
- **Organization based:** each agricultural business operates in an isolated Organization workspace containing its Sites/Farms, Plots, Crop Seasons, members, workers, and records.
- **Cloud is an upgrade:** Free is local-only. Pro and Max add authenticated cloud backup/synchronization and multi-device access.
- **Secure by design:** membership, role permissions, organization boundaries, and subscription entitlements are enforced by trusted backend services—not only by the UI.
- **Traceable records:** operational and financial records carry ownership, timestamps, versioning, and deletion/audit metadata.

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
- Subscription and cloud synchronization

## Subscription overview

| Capability | Free | Pro | Max |
|---|---:|---:|---:|
| Organizations | 1 local | 1 | 1 |
| Sites/Farms | 1 | 3 | 10 |
| Active Crop Seasons | 1 | 5 | 15 |
| Active Workers | 10 | 100 | 500 |
| Offline operation | Yes | Yes | Yes |
| Cloud backup and sync | — | Yes | Yes |
| Multi-device access | — | Yes | Yes |
| Crop planning and schedules | Basic records | Included | Advanced / unlimited schedules |
| Reminders | — | Basic | Advanced |
| Targeted push to app users | — | — | Yes |

Plan limits and entitlements are configurable on the backend. “Unlimited” Max planning refers to planning/schedule items within the plan's active-season limit; it does not remove the 15-active-season limit. SMS or other messaging to workers who do not have app accounts requires a separate provider integration and may incur additional costs.

## Technology direction

- Flutter / Dart (Android-first)
- GetX for presentation state and dependency management
- Sembast for the primary local database
- Firebase Authentication for paid cloud access
- Cloud Firestore for synchronized organization data
- Firebase Cloud Functions for trusted business logic and entitlement checks
- Firebase Storage for supported files and images
- Firebase Cloud Messaging (FCM) for app-user push notifications

These are the approved architecture choices for the initial implementation; detailed decisions are documented in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Documentation

- [Product overview](docs/PRODUCT_OVERVIEW.md)
- [Architecture](docs/ARCHITECTURE.md)
- [Data model](docs/DATA_MODEL.md)
- [Subscription plans](docs/SUBSCRIPTION_PLANS.md)
- [Offline and sync design](docs/OFFLINE_AND_SYNC.md)
- [Security and access control](docs/SECURITY_AND_ACCESS.md)
- [Crop planning and schedules](docs/CROP_PLANNING_AND_SCHEDULES.md)
- [Development roadmap](docs/ROADMAP.md)
- [Development guidelines](docs/DEVELOPMENT_GUIDELINES.md)
- [Architecture decisions](docs/DECISIONS.md)
- [Branding](docs/BRANDING.md)

## Project status

**Status: Architecture and requirements baseline.** This repository is being initialized with product and technical documentation. Application implementation, Firebase project configuration, production security rules, subscription billing, and deployment environments must be added and verified in subsequent development stages.

## Repository

https://github.com/prasannakrishi/agroledger
