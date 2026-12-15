import 'dart:async';

import 'package:get/get.dart';

import '../../core/errors/app_exception.dart';
import '../../domain/entities/farm.dart';
import '../../domain/repositories/farm_repository.dart';

class FarmDetailController extends GetxController {
  FarmDetailController(this._repository, this.farmId);

  final FarmRepository _repository;
  final String farmId;

  final Rxn<Farm> farm = Rxn<Farm>();
  final RxBool isLoading = true.obs;
  final RxnString errorMessage = RxnString();

  StreamSubscription<Farm?>? _subscription;

  @override
  void onInit() {
    super.onInit();
    _subscription = _repository.watchFarm(farmId).listen(
      (value) {
        farm.value = value;
        isLoading.value = false;
      },
      onError: (Object error) {
        errorMessage.value = userMessageFor(error);
        isLoading.value = false;
      },
    );
  }

  /// Returns true when the farm was deleted. On failure the message is
  /// exposed through [errorMessage].
  Future<bool> delete() async {
    try {
      await _repository.deleteFarm(farmId);
      return true;
    } catch (error) {
      errorMessage.value = userMessageFor(error);
      return false;
    }
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}
