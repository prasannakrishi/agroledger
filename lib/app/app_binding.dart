import 'package:get/get.dart';

import '../config/app_config.dart';
import '../database/app_database.dart';
import '../database/connection.dart';
import 'database_service.dart';

/// Registers app-wide singletons. Nothing here touches the network: the
/// database connection opens lazily on the first local query.
class AppBinding extends Bindings {
  AppBinding(this.config);

  final AppConfig config;

  @override
  void dependencies() {
    Get.put<AppConfig>(config, permanent: true);
    Get.put<DatabaseService>(
      DatabaseService(AppDatabase(openAppConnection(config))),
      permanent: true,
    );
  }
}
