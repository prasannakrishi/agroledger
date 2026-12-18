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

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'localOwnerId': localOwnerId,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Workspace.fromMap(Map<String, dynamic> map) => Workspace(
        id: map['id'] as String,
        name: map['name'] as String,
        localOwnerId: map['localOwnerId'] as String,
        createdAt: DateTime.parse(map['createdAt'] as String),
      );
}
