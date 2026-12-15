# Development Guidelines

## 1. General rules

- Keep the application offline-first.
- Use Sembast as the only primary local database unless an architecture decision explicitly changes this.
- Keep one Flutter app and one codebase for Free, Pro, and Max.
- Preserve Organization and workspace isolation from the first implementation.
- Prefer small, reviewable, file-by-file changes.
- Do not perform unrelated refactors while implementing a feature or bug fix.
- Do not claim a feature is complete without verification evidence.

## 2. Architecture boundaries

- GetX controllers manage presentation state and call use cases.
- Use cases contain application workflows.
- Domain entities and repository contracts must not depend on Flutter or Firebase.
- Data sources encapsulate Sembast and Firebase APIs.
- Business rules and calculations must not be embedded in widgets.
- Keep plan entitlements and permission checks centralized.

## 3. Local-first behavior

- Read application data from local repositories.
- Persist local changes before attempting network synchronization.
- Keep Free users independent of authentication and network access.
- Do not delete local data on logout, expiry, or downgrade.
- Make migrations explicit and test old-to-new database upgrades.

## 4. Code quality

- Use null safety and clear, consistent naming.
- Keep functions focused and avoid duplicated business logic.
- Add tests for calculations, validation, repositories, migrations, and sync behavior.
- Run formatter, analyzer, and relevant tests for changed code.
- Never commit generated secrets or machine-specific configuration.

## 5. Git workflow

- Use descriptive feature branches for substantial work.
- Keep commits focused and use imperative commit messages.
- Do not force-push shared branches without explicit approval.
- Review the diff before committing.
- Keep `main` releasable; use pull requests for risky or cross-cutting changes.

## 6. Documentation

Update the relevant document whenever a confirmed architecture, schema, entitlement, or workflow decision changes. Mark unresolved decisions as open; do not turn assumptions into approved requirements.
