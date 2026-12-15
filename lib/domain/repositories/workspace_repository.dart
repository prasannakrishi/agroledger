import '../entities/workspace.dart';

abstract class WorkspaceRepository {
  /// Loads the active local workspace, creating it on first launch.
  ///
  /// Must work with no network and no authentication. Must be idempotent:
  /// calling it again returns the same workspace.
  Future<Workspace> getOrCreateActiveWorkspace();
}
