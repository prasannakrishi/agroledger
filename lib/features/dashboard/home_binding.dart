import 'package:get/get.dart';

import '../../domain/repositories/farm_repository.dart';
import '../farms/farm_list_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FarmListController>(
      () => FarmListController(Get.find<FarmRepository>()),
    );
  }
}
