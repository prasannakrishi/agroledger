import 'package:drift/drift.dart';

import '../../core/errors/app_exception.dart';
import '../../core/utils/id_generator.dart';
import '../../database/app_database.dart';
import '../../domain/entities/workspace.dart';
import '../../domain/repositories/workspace_repository.dart';

class DriftWorkspaceRepository implements WorkspaceRepository {
  DriftWorkspaceRepository(
    this._db, {
    Clock clock = systemClock,
    IdGenerator newId = generateUuidV4,
  })  : _clock = clock,
        _newId = newId;

  static const String activeWorkspaceKey = 'active_workspace_id';
  static const String defaultWorkspaceName = 'My Farm Workspace';

  final AppDatabase _db;
  final Clock _clock;
  final IdGenerator _newId;

  @override
  Future<Workspace> getOrCreateActiveWorkspace() async {
    try {
      final row = await _db.transaction(() async {
        final existing = await _findExisting();
        final workspace = existing ?? await _create();
        await _db.into(_db.appMeta).insertOnConflictUpdate(
              AppMetaCompanion.insert(
                metaKey: activeWorkspaceKey,
                metaValue: workspace.id,
              ),
            );
        return workspace;
      });
      return _toDomain(row);
    } on AppException {
      rethrow;
    } catch (error) {
      throw PersistenceException(
        'Could not load or create the local workspace.',
        cause: error,
      );
    }
  }

  /// Prefers the workspace the pointer refers to. If the pointer is missing or
  /// stale it falls back to the oldest workspace so existing data is never
  /// orphaned by creating a second workspace.
  Future<WorkspaceRow?> _findExisting() async {
    final pointer = await (_db.select(_db.appMeta)
          ..where((t) => t.metaKey.equals(activeWorkspaceKey)))
        .getSingleOrNull();
    if (pointer != null) {
      final pointed = await (_db.select(_db.workspaces)
            ..where((t) => t.id.equals(pointer.metaValue)))
          .getSingleOrNull();
      if (pointed != null) {
        return pointed;
      }
    }
    return (_db.select(_db.workspaces)
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)])
          ..limit(1))
        .getSingleOrNull();
  }

  Future<WorkspaceRow> _create() async {
    final id = _newId();
    final now = _clock();
    await _db.into(_db.workspaces).insert(
          WorkspacesCompanion.insert(
            id: id,
            name: defaultWorkspaceName,
            localOwnerId: _newId(),
            createdAt: now,
            updatedAt: now,
          ),
        );
    return (_db.select(_db.workspaces)..where((t) => t.id.equals(id)))
        .getSingle();
  }

  Workspace _toDomain(WorkspaceRow row) {
    return Workspace(
      id: row.id,
      name: row.name,
      localOwnerId: row.localOwnerId,
      createdAt: row.createdAt,
    );
  }
}
