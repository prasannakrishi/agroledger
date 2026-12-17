# Data Model and Record Conventions

## 1. Tenant hierarchy

> **Terminology note (ADR-014, 2026-12-16):** the local Drift schema implemented so far uses `Workspace → Farm → Land → Plot`. A *Workspace* is the local stand-in for an Organization, and a *Farm* is what this document calls a *Site/Farm*; *Land* is an additional level between Farm and Plot. The cloud-model text below still says Organization/Site until the owner reconciles the terminology (listed under "Open decisions" in `DECISIONS.md`). Do not rename either side without that approval.

`Organization → Site → Plot → Crop Season`

Workers are Organization-scoped and may be assigned to more than one Site. A Crop Season belongs to an Organization and Site; plot assignments may be one-to-many depending on the crop workflow.

The cloud model uses normalized PostgreSQL tables and foreign keys. The local Drift/SQLite schema mirrors the business entities needed for offline operation, with local-only sync metadata kept separate where appropriate.

## 2. PostgreSQL table conventions

- Use UUID primary keys for cloud entities. Generate stable client-side UUIDs before local save so the same ID is retained during synchronization.
- Every Organization-owned table must have a non-null `organization_id`.
- Use tenant-aware foreign keys and constraints so related records cannot accidentally cross Organizations.
- Add nullable `site_id`, `plot_id`, and `crop_season_id` only where the entity's scope requires them.
- Use `timestamptz` for persisted instants and retain local business date/time/timezone where farm operations require calendar semantics.
- Use `numeric(p,s)` or integer minor units for money; define currency and rounding rules. Never use floating-point for financial amounts.
- Use explicit indexes for common filters and joins; validate indexes against actual query plans and usage.
- Enable RLS on all tenant tables exposed to the client API.

## 3. Common record metadata

Business records should use these fields where applicable:

| Field | Purpose |
|---|---|
| `id` | Stable UUID primary key |
| `organization_id` | Owning Organization; required for tenant-owned records |
| `site_id` | Related Site; nullable for organization-wide records |
| `plot_id` | Related Plot; nullable where not relevant |
| `crop_season_id` | Related Crop Season; nullable where not relevant |
| `created_at` | Creation timestamp |
| `updated_at` | Last modification timestamp |
| `created_by` | Creating app user or local actor reference |
| `updated_by` | Last modifying actor |
| `version` | Monotonic or otherwise well-defined record version |
| `deleted_at` | Nullable soft-delete timestamp for synchronized records |

Local Drift tables may use Dart-style field names if mapping is explicit and consistent. Keep server-generated audit timestamps authoritative for cloud operations.

## 4. Core relational entities

- **profiles:** app-user profile linked to Supabase Auth user ID.
- **organizations:** business profile, preferences, designated owner identity, and subscription relationship.
- **organization_members:** user-to-Organization membership, role, capabilities, status, and assigned scope.
- **organization_owner_identities:** unique mapping for the single designated Google owner identity per Organization.
- **sites / plots:** farm locations and field subdivisions.
- **crop_seasons:** crop, variety, dates, status, Site/Plot links, targets, and plans.
- **workers:** Organization-owned worker records, active/archive status, and contact details.
- **worker_site_assignments:** many-to-many assignment of workers to Sites.
- **attendance:** worker, work date, attendance status, shift/work details, and wage calculation references.
- **schedules:** planned operation, date/time, Site/Plot, assigned app user, worker assignments, status, and actual completion.
- **expenses:** category, amount, date, payee/reference, attachments, and accounting status.
- **purchases:** supplier, items, quantities, gross/paid/outstanding amounts.
- **payments:** cash/bank/payment transaction and the payable/receivable it settles.
- **parties:** one Organization/workspace-owned shared contact master with multiple roles (Customer, Supplier, Employee, Worker, Contractor, Service Provider, Landowner, Other); role-specific details are modeled separately. Transactions reference the stable Party ID. Do not maintain duplicate customer and supplier masters for the same party.
- **production_records:** crop/season, quantity, quality, unit, date, and storage/location.
- **sales:** customer, product/production reference, quantity, rate, total, and settlement status.
- **audit_logs:** sensitive changes and financial actions.
- **sync_operations:** optional server-side idempotency records for operations that require deduplication.

Workers are records, not authentication users. Do not create Supabase Auth accounts for workers by default.

## 5. Financial integrity

Keep purchases/expenses distinct from payments. Example: a purchase of NPR 50,000 with NPR 30,000 paid leaves NPR 20,000 outstanding. A payment reduces the relevant payable; it does not rewrite the original purchase amount.

Attendance may generate labor payable according to wage settings. Payment entries settle liabilities and must preserve the original attendance and wage calculation history.

For synchronized financial records, prefer reversal/adjustment entries or auditable soft deletion over destructive hard deletion. Use database transactions for multi-row financial operations.

## 6. Identity and ownership

A worker record is not an authentication identity. App users and Organization memberships are separate concepts. The Supabase Auth user UUID is the canonical cloud actor identity. Keep a mapping between stable local IDs and cloud IDs only where needed; preferably create client UUIDs that remain identical in both stores.

Never rely on a display sequence or human-readable number as the database primary key.

## 7. Local versus cloud schema

Drift/SQLite is optimized for local queries, offline transactions, and sync metadata. PostgreSQL is the authoritative shared cloud store for paid Organizations. Keep entity meaning and stable IDs consistent, but local-only columns (sync state, retry counters, local workspace key) do not need to exist in cloud business tables.

Do not assume SQLite and PostgreSQL have identical SQL types or migration behavior. Maintain separate, tested migration paths.

## 8. Validation

Before implementation, define required fields, units, decimal precision, currency behavior, date semantics, referential integrity, deletion behavior, and offline conflict policy for each entity. Enforce critical invariants with PostgreSQL constraints, RLS, and trusted backend functions where appropriate.

## 9. App setup and workspace configuration
The setup model supports the approved guided local wizard without duplicating signup data.

- Signup-owned user/profile fields remain canonical; setup must not create duplicate owner name, mobile, organization name, registration number, or other already-captured profile fields.
- A workspace has type personal_farm or organization and a stable local UUID. Store the fixed current country code NP.
- Store Nepal address components using stable codes/IDs where available: province, district, municipality/rural municipality, ward, and optional local address.
- Store selected activity category IDs and activity IDs as normalized workspace configuration. Catalogue entries are configuration-driven, localized, versioned, and extensible.
- Store activity-specific farm configuration separately so the next step can render fields from selected activity definitions.
- Store each area/measurement as numeric value plus its own unit code. Preserve the original value and unit; an optional normalized value may support calculations. Do not impose a global land/weight/volume unit.
- Store currency code per workspace, default NPR but selectable. Fiscal-year start/end are optional and validated as a coherent range.
- Store accepted payment method codes as a collection.
- Regional preferences store selected language and Nepali date/time defaults. Number formatting is derived from selected language, not a separate field.
- Do not add current-local-setup fields for map coordinates/polygons or employee/headcount breakdown. These are future online/subscription setup extensions.

Setup progress is local and resumable. Workspace creation and completion must be idempotent. See [APP_SETUP_SPEC.md](APP_SETUP_SPEC.md).


## 10. Party master and contact references

Use a single `parties` entity for people and businesses that participate in operations or financial transactions. A Party may have multiple roles; role assignments must not create duplicate Party identities.

Suggested logical structure:
- `parties`: stable ID, display name, phone/contact details, address, notes, active status, timestamps, and optional source-contact metadata.
- `party_roles` (or an equivalent normalized role collection): Party ID, role code, and role-specific status/metadata.
- Role-specific detail records only where needed (for example Employee details and Worker wage classification). Employee and Worker are distinct roles.
- Optional `party_contact_links`: Party ID, contact provider, provider account/reference ID, and last imported/linked metadata. Never make a provider contact ID the Party primary key.
- Income/Expense and other relevant transactions reference `party_id`; they must not duplicate Party identity fields as their canonical counterparty record.

Android device contacts are an optional local import source for Free/local use. Google Contacts is an optional Pro/paid integration requiring explicit OAuth scopes/consent. Imported contact data is copied into the local Party master and remains usable offline. Contact deletion/revocation must not delete Party records or historical transactions.

Do not use a Party-level `crop_season_id`. Season association belongs on the operational/financial transaction only when that transaction is related to a production cycle. Party browsing has no Season-wise filter.

Detailed behavior is specified in [PARTY_MANAGEMENT_SPEC.md](PARTY_MANAGEMENT_SPEC.md).


## 11. Attendance and labour records

Attendance uses Party IDs from the shared Party master; do not create a second worker identity store. A Party may have Worker and Contractor roles. Employee and Worker remain distinct roles.

The logical attendance/work model must distinguish:
- **Attendance record:** work date, participating Party, Present/Absent status, optional check-in/check-out and one break entry.
- **Work record:** work description, main/payable Party (for contractor work), participating worker Party IDs, optional Farm/Season/Crop/activity references, quantity, unit, rate, total, and optional equal-share display setting.
- **Wage accrual/payable:** amount owed to the payable Party, kept separate from payment settlement.
- **Payment:** references and settles the relevant payable; do not duplicate expense recognition.

Wage modes are Daily Wage, Enter Wage Each Day, Attendance Only, and Quantity × Rate. Quantity × Rate is shared by weight, hours, overtime, and other measured work. Save the unit, quantity, rate, and calculated amount as a historical snapshot. See [ATTENDANCE_SPEC.md](ATTENDANCE_SPEC.md) for the approved product rules.
