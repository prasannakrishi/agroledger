# Architecture Decision Log

This document records confirmed product and architecture decisions. New decisions should include context, decision, consequences, and date.

## ADR-001 — One application for all plans
**Status:** Accepted

Free, Pro, and Max use one Flutter application and one codebase. Feature availability is entitlement-driven.

## ADR-002 — Offline-first local database
**Status:** Accepted

Sembast is the primary local database for all plans. Local reads and writes remain the normal application path. Firestore is the paid cloud synchronization backend, not the primary UI data source. Drift is not part of the initial design.

## ADR-003 — Free use without login
**Status:** Accepted

Free users can use the app locally without account login. Cloud backup/sync and multi-device access are paid-plan capabilities.

## ADR-004 — Organization-level subscription
**Status:** Accepted

A subscription belongs to an Organization, not to an individual staff member. Google authentication and paid entitlement are separate checks.

## ADR-005 — Organization and member identity
**Status:** Accepted with implementation details to validate

Each Organization has one designated owner Google identity. Multiple authorized app users may be members of that Organization using their own authenticated identities. Worker records do not require login accounts.

## ADR-006 — Worker records
**Status:** Accepted

Workers are Organization-scoped records and can be assigned to multiple Sites. Only active workers count against the active-worker plan limit.

## ADR-007 — Initial plan limits
**Status:** Accepted baseline

- Free: 1 local Organization, 1 Site, 1 active Crop Season, 10 active Workers.
- Pro: 1 Organization, 3 Sites, 5 active Crop Seasons, 100 active Workers.
- Max: 1 Organization, 10 Sites, 15 active Crop Seasons, 500 active Workers.

Historical/archived data is retained and does not count as active where stated.

## ADR-008 — Max unlimited planning interpretation
**Status:** Accepted interpretation; commercial copy should be confirmed

Max supports unlimited planning/schedule items within the limit of 15 active Crop Seasons. It does not currently mean unlimited active Crop Seasons.

## ADR-009 — Backend-enforced tenant security
**Status:** Accepted

Organization membership, role permissions, subscription entitlements, and plan limits must be enforced by Firestore Security Rules and trusted backend functions. Client-only checks are insufficient.

## ADR-010 — Worker notification channel
**Status:** Accepted constraint

FCM targets authorized app users. Workers without app accounts require a separately integrated external channel such as SMS; this may incur additional cost.

## Open decisions

- Subscription prices, billing interval, gateway, taxes, refunds, grace period.
- Final meaning and detailed scope of Pro basic reminders.
- Storage quotas and retention policy.
- Organization invitation and account recovery flows.
- Whether one authenticated member may belong to multiple Organizations.
- Final cloud schema, indexes, conflict policy per entity, and data export/deletion policy.
- Web/desktop platform delivery timing.
