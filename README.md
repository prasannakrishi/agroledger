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
- **Cost-aware architecture:** use relational open standards and managed services selectively; avoid unnecessary paid infrastructure and keep provider-specific code behind interfaces.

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

- **Flutter / Dart:** Android-first client and single application codebase.
- **GetX:** presentation state and dependency management.
- **Drift + SQLite:** primary local database for Free, Pro, and Max; all core screens read from local repositories.
- **Supabase Auth:** Google OAuth sign-in for paid cloud access and authorized app members.
- **Supabase PostgreSQL:** relational, organization-scoped cloud database with Row Level Security (RLS).
- **Supabase Edge Functions / PostgreSQL functions:** trusted server-side workflows and privileged operations where needed.
- **Supabase Storage:** organization logos, receipts, and supported attachments.
- **Firebase Cloud Messaging (FCM):** push notifications to authorized app users; Firebase is retained only for this notification capability unless a later ADR changes it.

Keep local and remote implementations behind repository/data-source interfaces. Do not couple domain logic or GetX controllers directly to Drift or Supabase APIs. See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Cost strategy

- Use the local Supabase CLI stack for development where practical, avoiding always-on cloud environments during early development.
- Start with the Supabase Free tier for development/controlled evaluation only, accepting its quotas and inactivity pause behavior.
- Before users rely on cloud availability, select a production plan with backups and no inactivity pause; validate current pricing and expected storage, egress, and compute against real usage.
- Keep development and production credentials/data isolated. Do not create extra hosted environments until they provide clear value.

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

**Status: Architecture and requirements baseline.** This repository contains the approved product and technical baseline. Application implementation, Supabase project/schema configuration, production RLS policies, subscription billing, notification delivery, and deployment environments must be added and verified in subsequent development stages.

## Repository

https://github.com/prasannakrishi/agroledger
