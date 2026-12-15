import 'dart:async';

import 'package:agroledger/core/errors/app_exception.dart';
import 'package:agroledger/domain/entities/farm.dart';
import 'package:agroledger/domain/repositories/farm_repository.dart';

/// In-memory [FarmRepository] for widget tests. It applies the same domain
/// validation and duplicate-name rule as the Drift implementation; database
/// behaviour itself is covered by the Drift repository tests.
class InMemoryFarmRepository implements FarmRepository {
  final Map<String, Farm> _farms = <String, Farm>{};
  final StreamController<void> _changes = StreamController<void>.broadcast();
  int _counter = 0;
  DateTime _now = DateTime.utc(2026, 1, 1);

  DateTime _tick() {
    _now = _now.add(const Duration(minutes: 1));
    return _now;
  }

  List<Farm> _snapshot() {
    final list = _farms.values.toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return list;
  }

  Stream<T> _watch<T>(T Function() read) {
    late final StreamController<T> controller;
    StreamSubscription<void>? subscription;
    controller = StreamController<T>(
      onListen: () {
        controller.add(read());
        subscription = _changes.stream.listen((_) => controller.add(read()));
      },
      onCancel: () async {
        await subscription?.cancel();
      },
    );
    return controller.stream;
  }

  void _ensureNameAvailable(String name, {String? excludeId}) {
    final taken = _farms.values.any(
      (f) => f.id != excludeId && f.name.toLowerCase() == name.toLowerCase(),
    );
    if (taken) {
      throw const ValidationException({
        'name': 'A farm with this name already exists.',
      });
    }
  }

  @override
  Stream<List<Farm>> watchFarms() => _watch<List<Farm>>(_snapshot);

  @override
  Stream<Farm?> watchFarm(String id) => _watch<Farm?>(() => _farms[id]);

  @override
  Future<List<Farm>> getFarms() async => _snapshot();

  @override
  Future<Farm?> getFarm(String id) async => _farms[id];

  @override
  Future<Farm> createFarm(FarmDraft draft) async {
    final valid = draft.validated();
    _ensureNameAvailable(valid.name);
    final now = _tick();
    final farm = Farm(
      id: 'farm-${++_counter}',
      workspaceId: 'ws-1',
      name: valid.name,
      location: valid.location,
      description: valid.description,
      createdAt: now,
      updatedAt: now,
      version: 1,
    );
    _farms[farm.id] = farm;
    _changes.add(null);
    return farm;
  }

  @override
  Future<Farm> updateFarm(String id, FarmDraft draft) async {
    final valid = draft.validated();
    final current = _farms[id];
    if (current == null) {
      throw const NotFoundException('This farm could not be found.');
    }
    _ensureNameAvailable(valid.name, excludeId: id);
    final updated = Farm(
      id: id,
      workspaceId: current.workspaceId,
      name: valid.name,
      location: valid.location,
      description: valid.description,
      createdAt: current.createdAt,
      updatedAt: _tick(),
      version: current.version + 1,
    );
    _farms[id] = updated;
    _changes.add(null);
    return updated;
  }

  @override
  Future<void> deleteFarm(String id) async {
    if (_farms.remove(id) == null) {
      throw const NotFoundException('This farm could not be found.');
    }
    _changes.add(null);
  }
}
