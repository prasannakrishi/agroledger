# Foundation Verification & Basic Development Finalization Plan

This implementation plan establishes the verified technical foundation, hybrid cloud architecture (Drift + Supabase + Google Drive), open decisions register (`docs/OPEN_DECISIONS.md`), cloud sync architecture specification (`docs/CLOUD_SYNC_ARCHITECTURE.md`), and a comprehensive module breakdown for the Basic tier of AgroLedger.

## User Review Required

> [!IMPORTANT]
> - **Hybrid Storage Boundary**: Local SQLite/Drift remains the source of truth for offline-first operation. Supabase handles PostgreSQL relational synchronization and RLS. Google Drive (`drive.file` scope) handles attachments (photos, PDFs, QR images) and backup archives. Binary files are never stored in PostgreSQL.
> - **Entitlement & Grace Period**: Offline entitlement verification uses a configurable local cache and grace period without locking users out of local read access to their own farm data when offline.

## Open Questions

> [!NOTE]
> - **Android Application ID**: Final package name (e.g., `com.prasannakrishi.agroledger`) needs confirmation with the product owner.
> - **Payment Gateway & Billing**: Final selection of payment gateway (e.g., Esewa/Khalti/Stripe) and subscription pricing/intervals for Basic/Pro/Max/Ultra.

## Proposed Changes

### Documentation & Architecture Specs
- **[NEW] [CLOUD_SYNC_ARCHITECTURE.md](file:///C:/Users/Administrator/StudioProjects/agro_ledger/docs/CLOUD_SYNC_ARCHITECTURE.md)**: Detailed spec for Drift sync queue, Supabase PostgreSQL RLS sync, and Google Drive file upload queue with `drive.file` scope.
- **[NEW] [OPEN_DECISIONS.md](file:///C:/Users/Administrator/StudioProjects/agro_ledger/docs/OPEN_DECISIONS.md)**: Register of unresolved owner decisions (App ID, payment gateway, grace periods, offline cache validity).
- **[MODIFY] [IMPLEMENTATION_STATUS.md](file:///C:/Users/Administrator/StudioProjects/agro_ledger/docs/IMPLEMENTATION_STATUS.md)**: Reconcile status of Basic requirements across modules.
- **[MODIFY] [ARCHITECTURE.md](file:///C:/Users/Administrator/StudioProjects/agro_ledger/docs/ARCHITECTURE.md)**: Incorporate hybrid cloud architecture details.
- **[MODIFY] [ROADMAP.md](file:///C:/Users/Administrator/StudioProjects/agro_ledger/docs/ROADMAP.md)**: Finalize four-tier roadmap (Free, Basic, Pro, Max, Ultra).

### Basic Development Blueprint & Module Breakdown
- Define end-to-end module specifications for all 21 Basic modules (Dashboard, Farm, Land/Plot, Crop, Crop Season, Activities, Expenses, Income, Purchases, Customers, Production, Sales, Payments, Inventory, Workers, Attendance, Reminders, Reports, Export/Backup, Subscriptions, Cloud Sync).

## Verification Plan

### Automated Tests
- Exact Windows commands:
  ```powershell
  flutter pub get
  dart run build_runner build --delete-conflicting-outputs
  flutter analyze
  flutter test
  flutter build apk --debug
  ```

### Manual Verification
- Verify offline launch and local farm CRUD operations.
- Verify sync queue behavior and Google Drive attachment metadata handling.
