import 'package:drift/drift.dart';

import '../../core/errors/app_exception.dart';
import '../../core/utils/id_generator.dart';
import '../../database/app_database.dart';
import '../../domain/entities/farm.dart';
import '../../domain/repositories/farm_repository.dart';

/// Drift-backed [FarmRepository] scoped to a single workspace.
///
/// Deletion is soft (sets `deletedAt`) and cascades to the farm's land and
/// plots inside one transaction. Every write runs in a transaction so a
/// failure leaves no partial change.
class DriftFarmRepository implements FarmRepository {
  DriftFarmRepository(
    this._db, {
    required this.workspaceId,
    Clock clock = systemClock,
    IdGenerator newId = generateUuidV4,
  })  : _clock = clock,
        _newId = newId;

  final AppDatabase _db;
  final String workspaceId;
  final Clock _clock;
  final IdGenerator _newId;

  @override
  Stream<List<Farm>> watchFarms() {
    final query = _db.select(_db.farms)
      ..where((t) => t.workspaceId.equals(workspaceId) & t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm.asc(t.name.lower())]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Stream<Farm?> watchFarm(String id) {
    final query = _db.select(_db.farms)
      ..where(
        (t) =>
            t.id.equals(id) &
            t.workspaceId.equals(workspaceId) &
            t.deletedAt.isNull(),
      );
    return query
        .watchSingleOrNull()
        .map((row) => row == null ? null : _toDomain(row));
  }

  @override
  Future<List<Farm>> getFarms() {
    return _guard(() async {
      final query = _db.select(_db.farms)
        ..where(
          (t) => t.workspaceId.equals(workspaceId) & t.deletedAt.isNull(),
        )
        ..orderBy([(t) => OrderingTerm.asc(t.name.lower())]);
      final rows = await query.get();
      return rows.map(_toDomain).toList();
    });
  }

  @override
  Future<Farm?> getFarm(String id) {
    return _guard(() async {
      final row = await _findActive(id);
      return row == null ? null : _toDomain(row);
    });
  }

  @override
  Future<Farm> createFarm(FarmDraft draft) async {
    final valid = draft.validated();
    return _guard(() {
      return _db.transaction(() async {
        await _ensureNameAvailable(valid.name);
        final id = _newId();
        final now = _clock();
        await _db.into(_db.farms).insert(
              FarmsCompanion.insert(
                id: id,
                workspaceId: workspaceId,
                name: valid.name,
                location: Value(valid.location),
                description: Value(valid.description),
                createdAt: now,
                updatedAt: now,
              ),
            );
        final created = await _findActive(id);
        return _toDomain(created!);
      });
    });
  }

  @override
  Future<Farm> updateFarm(String id, FarmDraft draft) async {
    final valid = draft.validated();
    return _guard(() {
      return _db.transaction(() async {
        final current = await _findActive(id);
        if (current == null) {
          throw const NotFoundException('This farm could not be found.');
        }
        await _ensureNameAvailable(valid.name, excludeId: id);
        await (_db.update(_db.farms)..where((t) => t.id.equals(id))).write(
          FarmsCompanion(
            name: Value(valid.name),
            location: Value(valid.location),
            description: Value(valid.description),
            updatedAt: Value(_clock()),
            version: Value(current.version + 1),
          ),
        );
        final updated = await _findActive(id);
        return _toDomain(updated!);
      });
    });
  }

  @override
  Future<void> deleteFarm(String id) {
    return _guard(() {
      return _db.transaction(() async {
        final current = await _findActive(id);
        if (current == null) {
          throw const NotFoundException('This farm could not be found.');
        }
        final now = _clock();

        final lands = await (_db.select(_db.lands)
              ..where((t) => t.farmId.equals(id) & t.deletedAt.isNull()))
            .get();
        final landIds = lands.map((l) => l.id).toList();
        if (landIds.isNotEmpty) {
          await (_db.update(_db.plots)
                ..where((t) => t.landId.isIn(landIds) & t.deletedAt.isNull()))
              .write(PlotsCompanion(
            deletedAt: Value(now),
            updatedAt: Value(now),
          ));
          await (_db.update(_db.lands)..where((t) => t.id.isIn(landIds)))
              .write(LandsCompanion(
            deletedAt: Value(now),
            updatedAt: Value(now),
          ));
        }

        await (_db.update(_db.farms)..where((t) => t.id.equals(id))).write(
          FarmsCompanion(
            deletedAt: Value(now),
            updatedAt: Value(now),
            version: Value(current.version + 1),
          ),
        );
      });
    });
  }

  Future<FarmRow?> _findActive(String id) {
    return (_db.select(_db.farms)
          ..where(
            (t) =>
                t.id.equals(id) &
                t.workspaceId.equals(workspaceId) &
                t.deletedAt.isNull(),
          ))
        .getSingleOrNull();
  }

  Future<void> _ensureNameAvailable(String name, {String? excludeId}) async {
    final matches = await (_db.select(_db.farms)
          ..where(
            (t) =>
                t.workspaceId.equals(workspaceId) &
                t.deletedAt.isNull() &
                t.name.lower().equals(name.toLowerCase()),
          ))
        .get();
    if (matches.any((row) => row.id != excludeId)) {
      throw const ValidationException({
        'name': 'A farm with this name already exists.',
      });
    }
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on AppException {
      rethrow;
    } catch (error) {
      throw PersistenceException(
        'The farm data could not be saved or loaded.',
        cause: error,
      );
    }
  }

  Farm _toDomain(FarmRow row) {
    return Farm(
      id: row.id,
      workspaceId: row.workspaceId,
      name: row.name,
      location: row.location,
      description: row.description,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      version: row.version,
    );
  }
}
