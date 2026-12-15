import '../data/repositories/drift_farm_repository.dart';
import '../data/repositories/drift_workspace_repository.dart';
import '../database/app_database.dart';
import '../domain/entities/workspace.dart';
import '../domain/repositories/farm_repository.dart';

/// Result of the offline startup sequence.
class BootstrapResult {
  const BootstrapResult({required this.workspace, required this.farms});

  final Workspace workspace;
  final FarmRepository farms;
}

/// Offline startup: open the local database, then load or create the local
/// workspace. It performs no authentication and no network access.
class LocalBootstrap {
  LocalBootstrap(this._database);

  final AppDatabase _database;

  Future<BootstrapResult> run() async {
    final workspace =
        await DriftWorkspaceRepository(_database).getOrCreateActiveWorkspace();
    return BootstrapResult(
      workspace: workspace,
      farms: DriftFarmRepository(_database, workspaceId: workspace.id),
    );
  }
}
