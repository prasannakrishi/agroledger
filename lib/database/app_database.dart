import 'package:drift/drift.dart';

import 'tables.dart';

part 'app_database.g.dart';

/// One upgrade step that moves the schema to a specific version.
typedef MigrationStep = Future<void> Function(Migrator migrator);

/// The primary local business-data database (Drift over SQLite, ADR-011).
///
/// The database never talks to the network and has no dependency on Supabase,
/// authentication or any cloud service.
@DriftDatabase(tables: [Workspaces, AppMeta, Farms, Lands, Plots])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Current local schema version. Increase it together with a new entry in
  /// [migrationSteps] and a dumped schema (see docs/DATABASE.md).
  static const int currentSchemaVersion = 1;

  /// Upgrade steps keyed by the schema version each step migrates TO.
  /// Empty at version 1 because there is nothing to upgrade from yet.
  static final Map<int, MigrationStep> migrationSteps = <int, MigrationStep>{};

  @override
  int get schemaVersion => currentSchemaVersion;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        for (var version = from + 1; version <= to; version++) {
          final step = migrationSteps[version];
          if (step == null) {
            throw StateError(
              'Missing migration step for schema version $version '
              '(upgrading from $from to $to).',
            );
          }
          await step(m);
        }
      },
      beforeOpen: (OpeningDetails details) async {
        // SQLite does not enforce foreign keys unless asked to.
        await customStatement('PRAGMA foreign_keys = ON');
      },
    );
  }
}
