import '../entities/farm.dart';

/// Farms of one workspace. Implementations are scoped to that workspace.
abstract class FarmRepository {
  /// Emits the current farm list (sorted by name) and every later change.
  Stream<List<Farm>> watchFarms();

  /// Emits the farm with [id] (or null when missing/deleted) and later changes.
  Stream<Farm?> watchFarm(String id);

  Future<List<Farm>> getFarms();

  Future<Farm?> getFarm(String id);

  /// Throws `ValidationException` for invalid input or a duplicate name.
  Future<Farm> createFarm(FarmDraft draft);

  /// Throws `ValidationException` or `NotFoundException`.
  Future<Farm> updateFarm(String id, FarmDraft draft);

  /// Removes the farm (and its land/plots) from the app. Throws
  /// `NotFoundException` when it does not exist.
  Future<void> deleteFarm(String id);
}
