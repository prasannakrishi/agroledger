import 'package:get/get.dart';

import '../../core/errors/app_exception.dart';
import '../../domain/entities/farm.dart';
import '../../domain/repositories/farm_repository.dart';

/// State for creating (when [farmId] is null) or editing a farm.
class FarmFormController extends GetxController {
  FarmFormController(this._repository, {this.farmId});

  final FarmRepository _repository;
  final String? farmId;

  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;
  final RxMap<String, String> fieldErrors = <String, String>{}.obs;
  final RxnString formError = RxnString();

  bool get isEditing => farmId != null;

  /// Loads the farm being edited. Returns null when creating or on failure
  /// (the failure is shown through [formError]).
  Future<Farm?> loadExisting() async {
    final id = farmId;
    if (id == null) {
      return null;
    }
    isLoading.value = true;
    try {
      final farm = await _repository.getFarm(id);
      if (farm == null) {
        formError.value = 'This farm could not be found.';
      }
      return farm;
    } catch (error) {
      formError.value = userMessageFor(error);
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  /// Saves the form. Returns true on success.
  Future<bool> submit({
    required String name,
    String? location,
    String? description,
  }) async {
    if (isSaving.value) {
      return false;
    }
    fieldErrors.clear();
    formError.value = null;
    isSaving.value = true;
    try {
      final draft = FarmDraft(
        name: name,
        location: location,
        description: description,
      );
      final id = farmId;
      if (id == null) {
        await _repository.createFarm(draft);
      } else {
        await _repository.updateFarm(id, draft);
      }
      return true;
    } on ValidationException catch (error) {
      fieldErrors.assignAll(error.fieldErrors);
      return false;
    } catch (error) {
      formError.value = userMessageFor(error);
      return false;
    } finally {
      isSaving.value = false;
    }
  }
}
