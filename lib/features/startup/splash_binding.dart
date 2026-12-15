import 'package:get/get.dart';

import '../../app/database_service.dart';
import 'bootstrap_controller.dart';

class SplashBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<BootstrapController>(
      BootstrapController(Get.find<DatabaseService>().database),
    );
  }
}
