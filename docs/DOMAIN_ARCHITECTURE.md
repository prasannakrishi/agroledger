# Authoritative Domain Architecture

**Status:** LOCKED — approved by project owner, 2026-12-18  
**Supersedes:** Universal `Organization → Site → Plot → Crop Season` and `Workspace → Farm → Land → Plot` interpretations where they conflict with this model.

## 1. Canonical ownership hierarchy

```text
Organization OR Individual (account/workspace owner)
  └── Multiple Sites (subscription-entitled where applicable)
        └── Multiple concurrent Activities / Production Cycles
              ├── Type-specific operational records and logs
              ├── Shared financial records
              ├── Inputs / inventory consumption where applicable
              ├── Production / output records
              └── Sales and settlement records
```

- The top-level owner is either an **Organization** or an **Individual**. The owner is the account/workspace boundary and subscription subject where applicable. A Free Individual workspace must remain usable locally without mandatory login or internet.
- An owner may manage one or more **Sites**. A Site is a physical or operational location (farm, field location, pond facility, livestock facility, orchard, poultry unit, etc.). Multiple Sites are available according to subscription entitlements; do not invent numeric quotas.
- A Site may run multiple **Activities / Production Cycles concurrently**. Examples include crop production, dairy, livestock, poultry, aquaculture, orchard, nursery, and other configurable agricultural activities.
- An Activity / Production Cycle is the primary operational and cost-accounting unit. It owns its type-specific lifecycle, operational logs, inputs, labour allocation, output/production, and attributable costs/revenue.
- Activities may optionally reference relevant physical resources such as Land, Plot, pond, shed, barn, greenhouse, flock, herd, or equipment. No single resource type is mandatory for every activity.
- A Plot is not a universal parent of all production. Land/Plot belong to the land/field resource model and may be linked to crop or other location-based activities where relevant.
- Do not require a Season entity for every activity type. Crop workflows may use a Crop Season as a specialized activity/production-cycle type or linked crop-cycle detail. Dairy, poultry, livestock, aquaculture and other activities use suitable type-specific cycle/lifecycle concepts.

## 2. Operational and financial model

- Every Activity has its own operational history and attributable cost/output calculation.
- Common capabilities are shared across activity types: income, expenses, purchases, payments, receivables, payables, inventory/input movements, production/output, sales, and reports.
- Type-specific modules define their own forms, measurements, units, validation, and lifecycle. Do not force crop-only fields onto non-crop activities.
- A shared accounting/financial engine serves all activity types. Records may be linked to an Activity, Site, or owner scope according to their actual business meaning; Activity linkage is not mandatory for genuinely shared/overhead transactions.
- Preserve original transaction amounts and settlement history. Production completion must not automatically close financial settlement, inventory, or later sales.
- Labour/attendance and shared Party records can be allocated to the relevant Site and Activity without duplicating Party identity or financial records.
- Owner-level reports consolidate across Sites; Site-level reports consolidate across Activities; Activity-level reports show the detailed operational and financial result.

## 3. Identity, workspace and subscriptions

- **Organization** and **Individual** are alternative owner/workspace types, not parent-child levels.
- Authentication identity (login user) is distinct from the business owner/workspace record. Free Individual use remains local-first and does not require login.
- Paid cloud identity, membership, permissions and subscription entitlements must map to the owner/workspace boundary. Subscription limits may govern the number of Sites and paid capabilities, but exact quotas remain configurable and unapproved quotas must not be hardcoded.
- Local database remains the primary source of truth for app reads and writes, including while online. Cloud sync is an optional paid capability and must not be required for local operations.

## 4. Domain entity guidance

Recommended core concepts (names may map to existing local schema during migration):
- `OwnerWorkspace`: owner type (`individual` or `organization`), stable ID, profile and preferences.
- `Site`: owner ID, location/profile, status and metadata.
- `Activity` / `ProductionCycle`: owner ID, site ID, activity type, name, start/end dates, lifecycle status and type-specific configuration.
- `ActivityLog`: activity ID, operation type, business date/time, quantities, units, notes, attachments and actor.
- `Land` / `Plot` and other physical resources: optional resources linked to a Site and, where applicable, an Activity.
- Shared `Party`, attendance/work records, financial transactions, inventory, production and sales entities retain stable IDs and reference relevant owner/site/activity scopes.

This is a logical domain model, not an instruction to rename every current table immediately. Existing data must be migrated through explicit, tested schema migrations with no loss of records.

## 5. Non-negotiable design rules

1. Never model Plot as a mandatory parent for Dairy, Poultry, Fishery, Livestock, Orchard or other activities.
2. Never assume one Site can have only one active Activity.
3. Never make Crop Season the universal lifecycle for all activity types.
4. Keep shared accounting independent from crop-specific workflows.
5. Keep type-specific operational forms and calculations modular.
6. Support multiple Sites under an owner subject to entitlements, and multiple concurrent Activities within each Site.
7. Preserve offline-first behavior and local data ownership.
8. Do not implement or migrate database schemas based on this document without migration tests and preservation of existing records.

## 6. Migration note

The current implementation and older documents may still contain `Workspace`, `Farm`, `Land`, `Plot`, or `CropSeason` names and relationships. Treat them as legacy/current implementation mappings, not as authority to contradict this locked logical architecture. Before changing Drift tables or domain entities, prepare a mapping and migration plan from the current schema to OwnerWorkspace → Site → Activity/ProductionCycle, retaining optional Land/Plot resources and historical records.
