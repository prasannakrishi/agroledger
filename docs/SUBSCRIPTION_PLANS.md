# Subscription Plans and Entitlements

## 1. Commercial model

- One application and one codebase for all plans.
- Subscription is purchased and applied at the Organization level, not per staff user.
- Free supports local-only use without mandatory login.
- Pro and Max unlock cloud backup/sync and multi-device access.
- Google authentication and subscription validation are separate. A successful Google sign-in does not automatically grant paid features.
- Supabase Auth authenticates cloud users; PostgreSQL-backed Organization subscription records determine entitlements.

## 2. Initial plan baseline

| Limit / Feature | Free | Pro | Max |
|---|---:|---:|---:|
| Organizations | 1 local | 1 | 1 |
| Sites/Farms | 1 | 3 | 10 |
| Active Crop Seasons | 1 | 5 | 15 |
| Active Workers | 10 | 100 | 500 |
| Offline operation | Yes | Yes | Yes |
| Cloud backup/sync | No | Yes | Yes |
| Multi-device access | No | Yes | Yes |
| Crop planning | Basic | Included | Advanced |
| Schedules | Basic records | Next-day schedules | Unlimited schedule/planning items |
| Reminders | — | Basic | Advanced |
| Targeted push to selected app users | — | — | Yes |

“Unlimited” planning/schedules does not mean unlimited active Crop Seasons: the Max active-season limit remains 15 unless the commercial policy is formally revised.

## 3. Counting rules

- Active Worker means a Worker record with active status. Inactive/archived workers do not consume the active-worker allowance.
- Active Crop Season means a season in an active lifecycle state. Archived seasons retain historical data and do not consume the active-season allowance.
- Site and Organization limits are enforced by trusted backend operations when creating or activating records.
- Exact definitions of active statuses must be implemented consistently across app and backend.

## 4. Downgrade and expiry behavior

- Do not delete local or cloud historical data when a subscription expires or is downgraded.
- Continue to allow local access to existing data.
- Disable cloud writes/sync when entitlement is not valid, according to the final grace-period policy.
- If the Organization exceeds a lower plan's limits, retain existing records but block new activations/additions until it is within limits.
- Display a clear explanation and upgrade path; never silently hide or erase records.
- Preserve pending local operations during expiry; define whether they can sync after renewal and how conflicts are handled.

## 5. Enforcement

Store plan definitions and Organization subscription/entitlement state in PostgreSQL. The client may cache entitlements for display and offline behavior, but it is not authoritative.

Use RLS for tenant membership and row-level access. Use database constraints/functions and/or Supabase Edge Functions for operations that require trusted entitlement checks, atomic limit enforcement, payment webhooks, or privileged workflows. Never trust a client-supplied plan name, price, payment status, or limit.

## 6. Cost and usage controls

- Keep plan entitlements configurable in backend data rather than hardcoded in UI.
- Track database size, file storage, egress, Edge Function usage, and notification-provider costs.
- Compress and resize images before upload; avoid unnecessary duplicate files and large payloads.
- Prefer batched sync and efficient indexed queries over frequent polling.
- Set usage alerts and budget limits where supported. Review actual usage before upgrading infrastructure.
- Do not promise cloud availability on Supabase Free: free projects may pause after low activity and do not include automatic backups.

## 7. Still to decide

- Plan prices and billing interval
- Payment gateway and payment reconciliation
- Grace period and renewal policy
- Storage quotas and attachment limits
- Trial policy, refunds, taxes, and invoice requirements
- Exact Pro reminder behavior and Max notification delivery policy
- Whether additional sites/seasons/workers can be purchased as add-ons
- Production hosting tier and backup/restore objectives

Do not hardcode unapproved prices or payment provider details.
