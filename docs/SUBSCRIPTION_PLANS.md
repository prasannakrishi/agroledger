# Subscription Plans and Entitlements

## 1. Commercial model

- One application and one codebase for all plans.
- Subscription is purchased and applied at the Organization level, not per staff user.
- Free supports local-only use without mandatory login.
- Pro and Max unlock cloud backup/sync and multi-device access.
- Google authentication and subscription validation are separate. A successful Google sign-in does not automatically grant paid features.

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
- Site and Organization limits are enforced by the backend when creating or activating records.
- Exact definitions of active statuses must be implemented consistently across app and backend.

## 4. Downgrade and expiry behavior

- Do not delete local or cloud historical data when a subscription expires or is downgraded.
- Continue to allow local access to existing data.
- Disable cloud writes/sync when entitlement is not valid, according to the final grace-period policy.
- If the Organization exceeds a lower plan's limits, retain existing records but block new activations/additions until it is within limits.
- Display a clear explanation and upgrade path; never silently hide or erase records.

## 5. Enforcement

Store plan definitions and entitlements in backend-managed configuration. The client may cache entitlements for display and offline behavior, but server-side Cloud Functions and Security Rules must validate privileged cloud operations and prevent client-side plan bypass.

## 6. Still to decide

- Plan prices and billing interval
- Payment gateway and payment reconciliation
- Grace period and renewal policy
- Storage quotas and attachment limits
- Trial policy, refunds, taxes, and invoice requirements
- Exact Pro reminder behavior and Max notification delivery policy
- Whether additional sites/seasons/workers can be purchased as add-ons

Do not hardcode unapproved prices or payment provider details.
