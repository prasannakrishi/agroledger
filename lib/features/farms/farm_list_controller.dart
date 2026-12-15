import 'dart:async';

import 'package:get/get.dart';

import '../../core/errors/app_exception.dart';
import '../../domain/entities/farm.dart';
import '../../domain/repositories/farm_repository.dart';

/// Live list of the workspace's farms, shared by the dashboard and farm list.
class FarmListController extends GetxController {
  FarmListController(this._repository);

  final FarmRepository _repository;

  final RxList<Farm> farms = <Farm>[].obs;
  final RxBool isLoading = true.obs;
  final RxnString errorMessage = RxnString();

  StreamSubscription<List<Farm>>? _subscription;

  @override
  void onInit() {
    super.onInit();
    _listen();
  }

  void _listen() {
    isLoading.value = true;
    errorMessage.value = null;
    _subscription?.cancel();
    _subscription = _repository.watchFarms().listen(
      (items) {
        farms.assignAll(items);
        isLoading.value = false;
      },
      onError: (Object error) {
        errorMessage.value = userMessageFor(error);
        isLoading.value = false;
      },
    );
  }

  void retry() => _listen();

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}
