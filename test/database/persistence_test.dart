import 'dart:io';

import 'package:agroledger/app/local_bootstrap.dart';
import 'package:agroledger/data/repositories/drift_workspace_repository.dart';
import 'package:agroledger/database/app_database.dart';
import 'package:agroledger/domain/entities/farm.dart';
import 'package:agroledger/domain/entitlements/subscription.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Simulates "close the app and open it again" by closing the database and
/// opening a new [AppDatabase] on the same SQLite file.
void main() {
  late Directory directory;
  late File file;

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    directory = await Directory.systemTemp.createTemp('agroledger_test_');
    file = File('${directory.path}/agroledger_test.sqlite');
  });

  tearDown(() async {
    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
  });

  test('workspace and farms survive closing and reopening the database', () async {
    var db = AppDatabase(NativeDatabase(file));
    final firstRun = await LocalBootstrap(db).run();
    final created = await firstRun.farms.createFarm(
      const FarmDraft(name: 'Green Valley', location: 'Chitwan'),
    );
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    final secondRun = await LocalBootstrap(db).run();

    expect(secondRun.workspace.id, firstRun.workspace.id);
    expect(secondRun.workspace.localOwnerId, firstRun.workspace.localOwnerId);

    final farms = await secondRun.farms.getFarms();
    expect(farms, hasLength(1));
    expect(farms.single.id, created.id);
    expect(farms.single.name, 'Green Valley');
    expect(farms.single.location, 'Chitwan');
    await db.close();
  });

  test('edits and deletions also persist across a restart', () async {
    var db = AppDatabase(NativeDatabase(file));
    var run = await LocalBootstrap(db).run();
    final keep = await run.farms.createFarm(const FarmDraft(name: 'Keep'));
    final remove = await run.farms.createFarm(const FarmDraft(name: 'Remove'));
    await run.farms.updateFarm(keep.id, const FarmDraft(name: 'Keep Renamed'));
    await run.farms.deleteFarm(remove.id);
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    run = await LocalBootstrap(db).run();
    final farms = await run.farms.getFarms();

    expect(farms.map((f) => f.name), ['Keep Renamed']);
    await db.close();
  });

  test('startup resolves the local Free entitlements with no account', () async {
    final db = AppDatabase(NativeDatabase(file));
    final run = await LocalBootstrap(db).run();

    expect(run.entitlements.effectiveTier, SubscriptionTier.free);
    expect(run.entitlements.cloudSyncEnabled, isFalse);
    await db.close();
  });

  test('startup is idempotent: it never creates a second workspace', () async {
    final db = AppDatabase(NativeDatabase(file));
    final first = await LocalBootstrap(db).run();
    final second = await LocalBootstrap(db).run();

    expect(second.workspace.id, first.workspace.id);
    expect(await db.select(db.workspaces).get(), hasLength(1));
    await db.close();
  });

  test('startup recovers the existing workspace when the pointer is missing', () async {
    var db = AppDatabase(NativeDatabase(file));
    final first = await LocalBootstrap(db).run();
    await db.delete(db.appMeta).go();
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    final second = await LocalBootstrap(db).run();

    expect(second.workspace.id, first.workspace.id);
    expect(await db.select(db.workspaces).get(), hasLength(1));
    await db.close();
  });

  test('the schema version is stored in the file and unchanged on reopen', () async {
    var db = AppDatabase(NativeDatabase(file));
    await DriftWorkspaceRepository(db).getOrCreateActiveWorkspace();
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    final row = await db.customSelect('PRAGMA user_version').getSingle();
    expect(row.read<int>('user_version'), AppDatabase.currentSchemaVersion);
    await db.close();
  });
}
