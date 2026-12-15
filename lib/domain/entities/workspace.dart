/// A local workspace: the data scope everything else belongs to.
class Workspace {
  const Workspace({
    required this.id,
    required this.name,
    required this.localOwnerId,
    required this.createdAt,
  });

  final String id;
  final String name;

  /// Locally generated owner id (not a cloud identity).
  final String localOwnerId;
  final DateTime createdAt;
}
