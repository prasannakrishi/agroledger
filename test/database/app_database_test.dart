import 'package:agroledger/database/app_database.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('schema version is 1', () {
    expect(AppDatabase.currentSchemaVersion, 1);
    expect(db.schemaVersion, 1);
  });

  test('creates every Stage 1 table', () async {
    final rows = await db
        .customSelect(
          "SELECT name FROM sqlite_master "
          "WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
        )
        .get();
    final names = rows.map((row) => row.read<String>('name')).toSet();

    expect(names, containsAll(<String>['workspaces', 'app_meta', 'farms', 'lands', 'plots']));
  });

  test('creates the planned indexes', () async {
    final rows = await db
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'index'")
        .get();
    final names = rows.map((row) => row.read<String>('name')).toSet();

    expect(
      names,
      containsAll(<String>[
        'idx_farms_workspace_deleted',
        'idx_lands_farm_deleted',
        'idx_plots_land_deleted',
      ]),
    );
  });

  test('records the schema version in SQLite user_version', () async {
    final row = await db.customSelect('PRAGMA user_version').getSingle();
    expect(row.read<int>('user_version'), AppDatabase.currentSchemaVersion);
  });

  test('foreign key enforcement is switched on', () async {
    final row = await db.customSelect('PRAGMA foreign_keys').getSingle();
    expect(row.read<int>('foreign_keys'), 1);
  });

  test('rejects a farm that points to a missing workspace', () async {
    final now = DateTime.utc(2026, 1, 1);
    await expectLater(
      db.into(db.farms).insert(
            FarmsCompanion.insert(
              id: 'farm-1',
              workspaceId: 'missing-workspace',
              name: 'Orphan',
              createdAt: now,
              updatedAt: now,
            ),
          ),
      throwsA(anything),
    );
  });

  test('a failed transaction is rolled back completely', () async {
    final now = DateTime.utc(2026, 1, 1);
    await expectLater(
      db.transaction(() async {
        await db.into(db.workspaces).insert(
              WorkspacesCompanion.insert(
                id: 'ws-1',
                name: 'Workspace',
                localOwnerId: 'owner-1',
                createdAt: now,
                updatedAt: now,
              ),
            );
        throw StateError('simulated failure');
      }),
      throwsStateError,
    );

    expect(await db.select(db.workspaces).get(), isEmpty);
  });

  test('schema v1 has no upgrade steps registered yet', () {
    // Guard for the next version bump: when currentSchemaVersion becomes 2,
    // a step for version 2 must be added to AppDatabase.migrationSteps and this
    // test must be replaced by a real upgrade test (see docs/DATABASE.md).
    expect(AppDatabase.currentSchemaVersion, 1);
    expect(AppDatabase.migrationSteps, isEmpty);
  });
}
