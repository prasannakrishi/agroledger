import '../data/repositories/drift_farm_repository.dart';
import '../data/repositories/drift_workspace_repository.dart';
import '../database/app_database.dart';
import '../data/repositories/local_entitlement_repository.dart';
import '../domain/entitlements/entitlement_service.dart';
import '../domain/entitlements/entitlements.dart';
import '../domain/entitlements/plan_catalog.dart';
import '../domain/entities/workspace.dart';
import '../domain/repositories/farm_repository.dart';

/// Result of the offline startup sequence.
class BootstrapResult {
  const BootstrapResult({
    required this.workspace,
    required this.farms,
    required this.entitlements,
  });

  final Workspace workspace;
  final FarmRepository farms;

  /// What this workspace may use. Free (local-only) until a cloud stage can
  /// supply a server-confirmed subscription.
  final Entitlements entitlements;
}

/// Offline startup: open the local database, then load or create the local
/// workspace. It performs no authentication and no network access.
class LocalBootstrap {
  LocalBootstrap(this._database, {EntitlementService? entitlementService})
      : _entitlementService = entitlementService ??
            EntitlementService(
              catalog: PlanCatalog.builtIn(),
              repository: const LocalEntitlementRepository(),
            );

  final AppDatabase _database;
  final EntitlementService _entitlementService;

  Future<BootstrapResult> run() async {
    final workspace =
        await DriftWorkspaceRepository(_database).getOrCreateActiveWorkspace();
    final entitlements = await _entitlementService.resolve();
    return BootstrapResult(
      workspace: workspace,
      farms: DriftFarmRepository(_database, workspaceId: workspace.id),
      entitlements: entitlements,
    );
  }
}
