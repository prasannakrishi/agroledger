import 'package:agroledger/data/repositories/drift_workspace_repository.dart';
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

  test('creates a local workspace on first launch', () async {
    final workspace =
        await DriftWorkspaceRepository(db).getOrCreateActiveWorkspace();

    expect(workspace.id, isNotEmpty);
    expect(workspace.localOwnerId, isNotEmpty);
    expect(workspace.localOwnerId, isNot(workspace.id));
    expect(workspace.name, DriftWorkspaceRepository.defaultWorkspaceName);
  });

  test('returns the same workspace on later launches', () async {
    final repo = DriftWorkspaceRepository(db);
    final first = await repo.getOrCreateActiveWorkspace();
    final second = await repo.getOrCreateActiveWorkspace();

    expect(second.id, first.id);
    expect(second.localOwnerId, first.localOwnerId);
    expect(await db.select(db.workspaces).get(), hasLength(1));
  });

  test('stores the active workspace pointer', () async {
    final workspace =
        await DriftWorkspaceRepository(db).getOrCreateActiveWorkspace();
    final pointer = await (db.select(db.appMeta)
          ..where((t) => t.metaKey.equals(DriftWorkspaceRepository.activeWorkspaceKey)))
        .getSingle();

    expect(pointer.metaValue, workspace.id);
  });

  test('uses the injected clock and id generator', () async {
    final ids = <String>['workspace-id', 'owner-id'];
    final repo = DriftWorkspaceRepository(
      db,
      clock: () => DateTime.utc(2026, 3, 4, 5, 6, 7),
      newId: () => ids.removeAt(0),
    );

    final workspace = await repo.getOrCreateActiveWorkspace();

    expect(workspace.id, 'workspace-id');
    expect(workspace.localOwnerId, 'owner-id');
    expect(workspace.createdAt.toUtc(), DateTime.utc(2026, 3, 4, 5, 6, 7));
  });
}
