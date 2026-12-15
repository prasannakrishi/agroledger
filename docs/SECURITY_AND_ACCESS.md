# Security, Authentication, and Access Control

## 1. Authentication model

- Free local-only use must not require account login.
- Pro/Max cloud features require Google authentication.
- A designated Google Account is linked as the Organization's owner identity.
- Multiple authorized app users may be members of the same Organization using their own authenticated identities.
- A worker is a record only and does not receive an app login by default.
- Authentication does not replace membership authorization or subscription validation.

## 2. Roles

| Role | Intended access |
|---|---|
| Organization Owner | Full Organization control |
| Admin | Organization administration and broad operational access |
| Manager | Assigned Site operations and management |
| Supervisor | Assigned work, attendance, and schedules |
| Accountant | Financial records, payments, and reports |
| Viewer | Read-only access |
| Worker | Record only; no login |

Implement permissions as explicit capabilities rather than scattered role-name checks. Site assignments must constrain access where required.

## 3. Mandatory cloud authorization checks

Every cloud operation must validate:
1. Authenticated identity.
2. Active Organization membership.
3. Role/capability permission.
4. Organization ownership/tenant boundary.
5. Site scope where applicable.
6. Current subscription entitlement and relevant plan limit.
7. Valid record ownership and operation semantics.

UI-only restrictions are not security controls. Enforce tenant isolation in Firestore Security Rules and trusted Cloud Functions.

## 4. Tenant isolation

All Organization-owned documents must be scoped to the correct Organization. A user must not read or mutate another Organization's documents by changing a client-supplied `organizationId`.

Use a trusted mapping for the designated owner Google UID to Organization. Validate member access independently through membership records. Do not rely on an untrusted client-side Organization selector.

## 5. Data protection

- Never commit service-account keys, private keys, access tokens, signing secrets, or production credentials.
- Apply least-privilege Firebase rules.
- Validate uploaded file types, sizes, and ownership.
- Avoid logging authentication tokens, sensitive personal data, or full financial payloads.
- Provide secure account switching and workspace locking.
- Define backup retention, export, deletion, and privacy policies before production launch.

## 6. Notifications

FCM can target authorized app users with valid app installations. Workers without accounts cannot receive FCM directly. Worker notifications require SMS, WhatsApp, or another external channel, with separate integration, consent, and cost considerations.

## 7. Security verification

Before production, test cross-Organization reads/writes, revoked membership, role escalation, expired subscriptions, plan-limit bypass, malformed IDs, replayed operations, storage access, and unauthenticated requests using automated rules and backend tests.
