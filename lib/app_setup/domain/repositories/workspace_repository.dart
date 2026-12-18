import '../../../domain/entities/workspace.dart';

/// Repository for managing the active local workspace.
abstract class WorkspaceRepository {
  /// Get or create the active local workspace.
  /// Idempotent: multiple calls return the same workspace.
  Future<Workspace> getOrCreateActiveWorkspace();

  /// Save the workspace (used for persistence).
  Future<void> saveWorkspace(Workspace workspace);

  /// Get the current active workspace, if any.
  Future<Workspace?> getActiveWorkspace();
}