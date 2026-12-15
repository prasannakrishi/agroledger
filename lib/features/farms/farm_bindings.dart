import 'package:get/get.dart';

import '../../domain/repositories/farm_repository.dart';
import 'farm_detail_controller.dart';
import 'farm_form_controller.dart';

class FarmDetailBinding extends Bindings {
  @override
  void dependencies() {
    final id = Get.parameters['id'] ?? '';
    Get.lazyPut<FarmDetailController>(
      () => FarmDetailController(Get.find<FarmRepository>(), id),
    );
  }
}

/// Used by both `/farms/new` (no id) and `/farms/:id/edit`.
class FarmFormBinding extends Bindings {
  @override
  void dependencies() {
    final id = Get.parameters['id'];
    Get.lazyPut<FarmFormController>(
      () => FarmFormController(Get.find<FarmRepository>(), farmId: id),
    );
  }
}
