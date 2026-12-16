import 'package:get/get.dart';

import '../../app/local_bootstrap.dart';
import '../../app/routes.dart';
import '../../core/errors/app_exception.dart';
import '../../database/app_database.dart';
import '../../domain/entities/workspace.dart';
import '../../domain/entitlements/entitlements.dart';
import '../../domain/repositories/farm_repository.dart';

enum BootstrapStatus { loading, failed }

/// Runs the offline startup sequence behind the splash screen:
/// open local database -> load/create local workspace -> show language startup page.
/// No login and no network are involved.
class BootstrapController extends GetxController {
  BootstrapController(this._database);

  final AppDatabase _database;

  final Rx<BootstrapStatus> status = BootstrapStatus.loading.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onReady() {
    super.onReady();
    initialize();
  }

  Future<void> initialize() async {
    status.value = BootstrapStatus.loading;
    errorMessage.value = null;
    try {
      final result = await LocalBootstrap(_database).run();
      Get.put<Workspace>(result.workspace, permanent: true);
      Get.put<FarmRepository>(result.farms, permanent: true);
      Get.put<Entitlements>(result.entitlements, permanent: true);
      await Get.offAllNamed(Routes.startup);
    } catch (error) {
      errorMessage.value = userMessageFor(error);
      status.value = BootstrapStatus.failed;
    }
  }
}
