# Open Decisions Register

This document records unresolved architectural, product, and deployment decisions for AgroLedger.

| ID | Topic | Current Status / Proposed Approach | Owner Action Required |
|---|---|---|---|
| OD-01 | **Android Application ID** | Proposed: `com.prasannakrishi.agroledger` | Confirm final package name for Google Play Store publication. |
| OD-02 | **Payment Gateway Selection** | Proposed: Evaluate local (e.g. eSewa, Khalti) and global (Stripe/Google Play Billing) options. | Select primary payment processor for Basic/Pro/Max/Ultra subscription billing. |
| OD-03 | **Subscription Grace-Period Policy** | Proposed: Configurable grace period (e.g. 7–14 days) after renewal due date before cloud write access is restricted. Local read access is **never** locked. | Approve grace-period duration and offline caching rules. |
| OD-04 | **Offline Entitlement Cache Validity** | Proposed: Entitlements cached locally with cryptographic signature / timestamp; validated periodically upon cloud connectivity. | Confirm offline cache expiration threshold. |
| OD-05 | **Terminology Reconciliation** | Standardized: Workspace = Organization; Site/Farm = Farm; Plot/Field = Plot. | Finalize UI copy and localization strings. |
| OD-06 | **Free vs Basic Requirements** | Free: Local-only, offline, unthrottled essential farm management. Basic: Adds cloud sync, backup, Google OAuth, multi-device. | Re-verify feature gating alignment with product vision. |
