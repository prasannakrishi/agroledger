import 'package:agroledger/core/errors/app_exception.dart';
import 'package:agroledger/data/repositories/drift_farm_repository.dart';
import 'package:agroledger/data/repositories/drift_workspace_repository.dart';
import 'package:agroledger/database/app_database.dart';
import 'package:agroledger/domain/entities/farm.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late String workspaceId;
  late DriftFarmRepository repo;
  late DateTime now;

  DateTime tick() {
    now = now.add(const Duration(minutes: 1));
    return now;
  }

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    now = DateTime.utc(2026, 1, 1);
    db = AppDatabase(NativeDatabase.memory());
    final workspace =
        await DriftWorkspaceRepository(db).getOrCreateActiveWorkspace();
    workspaceId = workspace.id;
    repo = DriftFarmRepository(db, workspaceId: workspaceId, clock: tick);
  });

  tearDown(() async {
    await db.close();
  });

  group('create and read', () {
    test('creates a farm and reads it back', () async {
      final created = await repo.createFarm(
        const FarmDraft(
          name: ' Green Valley ',
          location: 'Chitwan',
          description: 'Rice and vegetables',
        ),
      );

      expect(created.name, 'Green Valley');
      expect(created.location, 'Chitwan');
      expect(created.description, 'Rice and vegetables');
      expect(created.workspaceId, workspaceId);
      expect(created.version, 1);
      expect(created.createdAt, created.updatedAt);

      final loaded = await repo.getFarm(created.id);
      expect(loaded, isNotNull);
      expect(loaded!.id, created.id);
      expect(loaded.name, 'Green Valley');
    });

    test('lists farms sorted by name ignoring case', () async {
      await repo.createFarm(const FarmDraft(name: 'banana farm'));
      await repo.createFarm(const FarmDraft(name: 'Apple Orchard'));
      await repo.createFarm(const FarmDraft(name: 'Cardamom Hills'));

      final farms = await repo.getFarms();

      expect(
        farms.map((f) => f.name),
        ['Apple Orchard', 'banana farm', 'Cardamom Hills'],
      );
    });

    test('returns null for an unknown id', () async {
      expect(await repo.getFarm('does-not-exist'), isNull);
    });
  });

  group('validation', () {
    test('rejects an empty name and stores nothing', () async {
      await expectLater(
        repo.createFarm(const FarmDraft(name: '  ')),
        throwsA(
          isA<ValidationException>()
              .having((e) => e.fieldErrors.keys, 'fields', contains('name')),
        ),
      );
      expect(await repo.getFarms(), isEmpty);
    });

    test('rejects a duplicate name ignoring case and surrounding spaces', () async {
      await repo.createFarm(const FarmDraft(name: 'Green Valley'));

      await expectLater(
        repo.createFarm(const FarmDraft(name: ' green valley ')),
        throwsA(isA<ValidationException>()),
      );
      expect(await repo.getFarms(), hasLength(1));
    });

    test('allows an edit that keeps the same name', () async {
      final farm = await repo.createFarm(const FarmDraft(name: 'Green Valley'));

      final updated = await repo.updateFarm(
        farm.id,
        const FarmDraft(name: 'Green Valley', location: 'Pokhara'),
      );

      expect(updated.location, 'Pokhara');
    });

    test('rejects renaming a farm to another farm\'s name', () async {
      await repo.createFarm(const FarmDraft(name: 'North'));
      final south = await repo.createFarm(const FarmDraft(name: 'South'));

      await expectLater(
        repo.updateFarm(south.id, const FarmDraft(name: 'north')),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('update', () {
    test('changes fields, bumps version and updatedAt, keeps createdAt', () async {
      final created = await repo.createFarm(const FarmDraft(name: 'Old name'));

      final updated = await repo.updateFarm(
        created.id,
        const FarmDraft(name: 'New name', location: 'Terai'),
      );

      expect(updated.id, created.id);
      expect(updated.name, 'New name');
      expect(updated.location, 'Terai');
      expect(updated.version, 2);
      expect(updated.createdAt, created.createdAt);
      expect(updated.updatedAt.isAfter(created.updatedAt), isTrue);
    });

    test('clears optional fields when they are blank', () async {
      final created = await repo.createFarm(
        const FarmDraft(name: 'Farm', location: 'Somewhere', description: 'Text'),
      );

      final updated = await repo.updateFarm(
        created.id,
        const FarmDraft(name: 'Farm', location: '', description: ''),
      );

      expect(updated.location, isNull);
      expect(updated.description, isNull);
    });

    test('throws NotFoundException for an unknown farm', () async {
      await expectLater(
        repo.updateFarm('missing', const FarmDraft(name: 'Name')),
        throwsA(isA<NotFoundException>()),
      );
    });
  });

  group('delete', () {
    test('removes the farm from reads but keeps the row (soft delete)', () async {
      final farm = await repo.createFarm(const FarmDraft(name: 'To delete'));

      await repo.deleteFarm(farm.id);

      expect(await repo.getFarms(), isEmpty);
      expect(await repo.getFarm(farm.id), isNull);
      final rows = await db.select(db.farms).get();
      expect(rows, hasLength(1));
      expect(rows.single.deletedAt, isNotNull);
      expect(rows.single.version, 2);
    });

    test('frees the name for reuse', () async {
      final farm = await repo.createFarm(const FarmDraft(name: 'Reusable'));
      await repo.deleteFarm(farm.id);

      final again = await repo.createFarm(const FarmDraft(name: 'Reusable'));

      expect(again.id, isNot(farm.id));
      expect(await repo.getFarms(), hasLength(1));
    });

    test('throws NotFoundException for an unknown or already deleted farm', () async {
      final farm = await repo.createFarm(const FarmDraft(name: 'Once'));
      await repo.deleteFarm(farm.id);

      await expectLater(
        repo.deleteFarm(farm.id),
        throwsA(isA<NotFoundException>()),
      );
      await expectLater(
        repo.deleteFarm('missing'),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('cascades the soft delete to land and plots', () async {
      final farm = await repo.createFarm(const FarmDraft(name: 'With land'));
      final stamp = DateTime.utc(2026, 1, 1);
      await db.into(db.lands).insert(
            LandsCompanion.insert(
              id: 'land-1',
              workspaceId: workspaceId,
              farmId: farm.id,
              name: 'North land',
              createdAt: stamp,
              updatedAt: stamp,
            ),
          );
      await db.into(db.plots).insert(
            PlotsCompanion.insert(
              id: 'plot-1',
              workspaceId: workspaceId,
              landId: 'land-1',
              name: 'Plot A',
              createdAt: stamp,
              updatedAt: stamp,
            ),
          );

      await repo.deleteFarm(farm.id);

      final land = await (db.select(db.lands)..where((t) => t.id.equals('land-1'))).getSingle();
      final plot = await (db.select(db.plots)..where((t) => t.id.equals('plot-1'))).getSingle();
      expect(land.deletedAt, isNotNull);
      expect(plot.deletedAt, isNotNull);
    });
  });

  group('workspace isolation', () {
    test('a repository only sees farms of its own workspace', () async {
      final stamp = DateTime.utc(2026, 1, 1);
      await db.into(db.workspaces).insert(
            WorkspacesCompanion.insert(
              id: 'other-workspace',
              name: 'Other',
              localOwnerId: 'other-owner',
              createdAt: stamp,
              updatedAt: stamp,
            ),
          );
      final other = DriftFarmRepository(db, workspaceId: 'other-workspace');

      final mine = await repo.createFarm(const FarmDraft(name: 'Mine'));
      final theirs = await other.createFarm(const FarmDraft(name: 'Theirs'));

      expect((await repo.getFarms()).map((f) => f.name), ['Mine']);
      expect((await other.getFarms()).map((f) => f.name), ['Theirs']);
      expect(await repo.getFarm(theirs.id), isNull);
      await expectLater(
        repo.deleteFarm(theirs.id),
        throwsA(isA<NotFoundException>()),
      );
      expect(await other.getFarm(theirs.id), isNotNull);
      expect(await repo.getFarm(mine.id), isNotNull);
    });
  });

  group('error handling', () {
    test('a database failure becomes PersistenceException and leaves no data', () async {
      final broken = DriftFarmRepository(db, workspaceId: 'no-such-workspace');

      await expectLater(
        broken.createFarm(const FarmDraft(name: 'Cannot save')),
        throwsA(isA<PersistenceException>()),
      );
      expect(await db.select(db.farms).get(), isEmpty);
    });
  });

  group('streams', () {
    test('watchFarms emits the initial list and every change', () async {
      final emissions = expectLater(
        repo.watchFarms().map((farms) => farms.map((f) => f.name).toList()),
        emitsInOrder(<Object>[
          <String>[],
          <String>['Alpha'],
          <String>['Alpha', 'Beta'],
          <String>['Beta'],
        ]),
      );

      final alpha = await repo.createFarm(const FarmDraft(name: 'Alpha'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await repo.createFarm(const FarmDraft(name: 'Beta'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await repo.deleteFarm(alpha.id);

      await emissions;
    });

    test('watchFarm emits changes to one farm and null after deletion', () async {
      final farm = await repo.createFarm(const FarmDraft(name: 'Watched'));

      final emissions = expectLater(
        repo.watchFarm(farm.id).map((f) => f?.name),
        emitsInOrder(<Object?>['Watched', 'Renamed', null]),
      );

      await Future<void>.delayed(const Duration(milliseconds: 20));
      await repo.updateFarm(farm.id, const FarmDraft(name: 'Renamed'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await repo.deleteFarm(farm.id);

      await emissions;
    });
  });
}
