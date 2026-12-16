import 'package:drift/drift.dart';

// Local schema, version 1.
//
// Conventions (docs/DATA_MODEL.md):
// - Primary keys are client-generated UUID strings.
// - `createdAt`/`updatedAt` are stored as instants (Drift stores DateTime as
//   unix time), never as formatted strings.
// - `version` increments on every update (groundwork for later sync).
// - `deletedAt` marks soft deletion; rows are not physically removed.
// - Hierarchy: Workspace -> Farm -> Land -> Plot.

/// A local workspace. Stage 1 creates exactly one, without any login.
@DataClassName('WorkspaceRow')
class Workspaces extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 120)();

  /// Locally generated owner identifier. It is NOT a cloud authentication UID.
  TextColumn get localOwnerId => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  IntColumn get version => integer().withDefault(const Constant(1))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Small key/value store for local application metadata (e.g. active workspace).
@DataClassName('AppMetaRow')
class AppMeta extends Table {
  TextColumn get metaKey => text()();
  TextColumn get metaValue => text()();

  @override
  Set<Column<Object>> get primaryKey => {metaKey};
}

@DataClassName('FarmRow')
@TableIndex(name: 'idx_farms_workspace_deleted', columns: {#workspaceId, #deletedAt})
class Farms extends Table {
  TextColumn get id => text()();
  TextColumn get workspaceId => text().references(Workspaces, #id)();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  TextColumn get location => text().nullable().withLength(max: 200)();
  TextColumn get description => text().nullable().withLength(max: 1000)();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        'FOREIGN KEY (workspace_id) REFERENCES workspaces (id)',
      ];
}

/// Schema only in Stage 1: no UI or repository yet (planned for Stage 2).
@DataClassName('LandRow')
@TableIndex(name: 'idx_lands_farm_deleted', columns: {#farmId, #deletedAt})
class Lands extends Table {
  TextColumn get id => text()();
  TextColumn get workspaceId => text().references(Workspaces, #id)();
  TextColumn get farmId => text().references(Farms, #id)();
  TextColumn get name => text().withLength(min: 1, max: 120)();

  /// Canonical area in square metres. Display units (bigha, kattha, ropani...)
  /// are a presentation concern converted from this value.
  RealColumn get areaSquareMeters => real().nullable()();
  TextColumn get notes => text().nullable().withLength(max: 1000)();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        'FOREIGN KEY (workspace_id) REFERENCES workspaces (id)',
        'FOREIGN KEY (farm_id) REFERENCES farms (id)',
      ];
}

/// Schema only in Stage 1: no UI or repository yet (planned for Stage 2).
@DataClassName('PlotRow')
@TableIndex(name: 'idx_plots_land_deleted', columns: {#landId, #deletedAt})
class Plots extends Table {
  TextColumn get id => text()();
  TextColumn get workspaceId => text().references(Workspaces, #id)();
  TextColumn get landId => text().references(Lands, #id)();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  RealColumn get areaSquareMeters => real().nullable()();
  TextColumn get notes => text().nullable().withLength(max: 1000)();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        'FOREIGN KEY (workspace_id) REFERENCES workspaces (id)',
        'FOREIGN KEY (land_id) REFERENCES lands (id)',
      ];
}
