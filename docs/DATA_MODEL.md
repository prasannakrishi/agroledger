# Data Model and Record Conventions

## 1. Tenant hierarchy

`Organization → Site → Plot → Crop Season`

Workers are Organization-scoped and may be assigned to more than one Site. A Crop Season belongs to an Organization and Site; plot assignments may be one-to-many depending on the crop workflow.

## 2. Common record metadata

Business records should use the following fields where applicable:

| Field | Purpose |
|---|---|
| `id` | Stable unique record identifier |
| `organizationId` | Owning Organization; required for tenant-owned records |
| `siteId` | Related Site; nullable for organization-wide records |
| `plotId` | Related Plot; nullable where not relevant |
| `cropSeasonId` | Related Crop Season; nullable where not relevant |
| `createdAt` | Creation timestamp |
| `updatedAt` | Last modification timestamp |
| `createdBy` | Creating app user or local actor |
| `updatedBy` | Last modifying actor |
| `version` | Monotonic or otherwise well-defined record version |
| `isDeleted` | Soft-delete marker where applicable |

Use consistent field naming and UTC timestamps for persisted instants. Keep the user's intended local date/time and timezone context for date-based farm operations where necessary.

## 3. Core entities

- Organization: legal/business profile, preferences, owner identity, subscription reference.
- Member: authenticated user membership, role, permissions, status, assigned Sites.
- Site: farm/location metadata and status.
- Plot: field boundary/area/identifier and parent Site.
- Crop Season: crop, variety, dates, status, Site/Plot links, targets and plans.
- Worker: personal/contact and employment details, active/archive status, Site assignments.
- Attendance: worker, work date, attendance status, work/shift details, wage calculation references.
- Schedule: planned operation, date/time, Site/Plot, assigned app user, workers, status, actual completion.
- Expense: category, amount, date, payee/reference, attachments and accounting status.
- Purchase: supplier, items, quantities, gross/paid/outstanding amounts.
- Payment: cash/bank/payment transaction and the payable/receivable it settles.
- Supplier and Customer: Organization-owned contact and account records.
- Production: crop/season, quantity, quality, unit, date, storage/location.
- Sale: customer, product/production reference, quantity, rate, total and settlement status.
- Audit Log: sensitive changes and financial actions.

## 4. Financial integrity

Keep purchases/expenses distinct from payments. Example: a purchase of NPR 50,000 with NPR 30,000 paid leaves NPR 20,000 outstanding. A payment reduces the relevant payable; it does not rewrite the original purchase amount.

Attendance may generate labor payable according to wage settings. Payment entries settle liabilities and must preserve the original attendance and wage calculation history.

For synchronized financial records, prefer reversal/adjustment entries or auditable soft deletion over destructive hard deletion.

## 5. Identity and ownership

A worker record is not an authentication identity. App users and Organization memberships are separate concepts. Use stable cloud IDs and stable local IDs with an explicit mapping when records are synchronized.

Never rely on a display sequence or human-readable number as the database primary key.

## 6. Validation

Before implementation, define required fields, units, decimal precision, currency behavior, date semantics, referential integrity, deletion behavior, and offline conflict policy for each entity. Enforce critical invariants in trusted backend code for cloud writes.
