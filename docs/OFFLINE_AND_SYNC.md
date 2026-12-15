# Offline-First and Cloud Synchronization

## 1. Source of truth

Sembast is the primary local application database for Free, Pro, and Max. Screens read from local repositories. All user changes are persisted locally first; paid cloud synchronization runs as a background process.

Free users remain fully local and do not need to sign in.

## 2. Write flow

1. Validate the operation locally.
2. Persist the record and a sync operation atomically where supported.
3. Update local projections/UI.
4. For an entitled paid workspace, enqueue the operation for remote synchronization.
5. Retry transient failures with bounded exponential backoff.
6. Mark the operation synced only after the server confirms acceptance.

## 3. Sync operation metadata

Each queued operation should have a stable operation ID, entity type, entity ID, organization ID, operation type, payload or payload reference, local version, creation time, retry count, and sync state.

Recommended states: `Pending`, `Syncing`, `Synced`, `Failed`, `Conflict`.

Operations must be idempotent. Replaying the same operation ID must not create duplicate financial or operational records.

## 4. Conflict handling

Define conflict behavior per entity and field. Do not apply a blanket last-write-wins policy to financial records. Preserve the server version, local version, and enough metadata for a user-visible resolution path when automatic merging is unsafe.

Use record versions and server-authoritative timestamps for cloud concurrency. Device time may be used for local operational dates but must not determine subscription validity.

## 5. Delete behavior

Use soft deletion or explicit tombstone operations for synchronized records. Local pending/failed deletes must remove or mark the local record consistently and must not reappear through stale projections. Financial records should use reversal/adjustment workflows where appropriate.

## 6. Workspace isolation

Separate local workspaces by environment, authenticated user/local owner, and Organization. Account or Organization switching must never expose another workspace's cached data. Logging out locks cloud access but must not automatically erase local records.

## 7. Subscription interaction

- Free: local operations only; no cloud queue processing.
- Pro/Max active: local-first writes plus cloud sync.
- Expired/downgraded: retain local data; stop disallowed cloud writes and preserve queued operations for a clearly defined later recovery policy.
- A plan upgrade should resume eligible synchronization without duplicating records.

## 8. Operational safeguards

Provide visible sync state, last successful sync time, pending/failed/conflict counts, retry controls, and diagnostic logs that avoid exposing secrets or unnecessary personal data. Test offline startup, airplane mode, reconnect, duplicate replay, partial failure, app restart, account switching, and subscription expiry.
