import '../../../domain/entities/workspace.dart';
import '../../domain/repositories/workspace_repository.dart';

/// Use case to get or create the active local workspace.
/// Idempotent: calling multiple times returns the same workspace.
class GetOrCreateActiveWorkspace {
  final WorkspaceRepository repository;

  GetOrCreateActiveWorkspace(this.repository);

  Future<Workspace> call() async {
    return repository.getOrCreateActiveWorkspace();
  }
}