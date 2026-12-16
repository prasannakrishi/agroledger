import 'package:agroledger/config/app_config.dart';
import 'package:agroledger/domain/entities/workspace.dart';
import 'package:agroledger/domain/entitlements/entitlements.dart';
import 'package:agroledger/domain/repositories/farm_repository.dart';
import 'package:get/get.dart';

/// App-wide dependencies for widget tests: no database, no network.
class TestBinding extends Bindings {
  TestBinding(this.repository);

  final FarmRepository repository;

  @override
  void dependencies() {
    Get.put<AppConfig>(
      const AppConfig(environment: AppEnvironment.dev),
      permanent: true,
    );
    Get.put<Workspace>(
      Workspace(
        id: 'ws-1',
        name: 'Test Workspace',
        localOwnerId: 'owner-1',
        createdAt: DateTime.utc(2026, 1, 1),
      ),
      permanent: true,
    );
    Get.put<FarmRepository>(repository, permanent: true);
    Get.put<Entitlements>(const Entitlements.free(), permanent: true);
  }
}
