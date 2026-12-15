import '../../core/errors/app_exception.dart';

/// A farming operation within a workspace. Hierarchy: Farm -> Land -> Plot.
class Farm {
  const Farm({
    required this.id,
    required this.workspaceId,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    required this.version,
    this.location,
    this.description,
  });

  final String id;
  final String workspaceId;
  final String name;
  final String? location;
  final String? description;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int version;
}

/// User-entered farm data, before it becomes a stored [Farm].
class FarmDraft {
  const FarmDraft({required this.name, this.location, this.description});

  static const int maxNameLength = 120;
  static const int maxLocationLength = 200;
  static const int maxDescriptionLength = 1000;

  final String name;
  final String? location;
  final String? description;

  /// Returns a trimmed, normalised copy or throws [ValidationException].
  FarmDraft validated() {
    final errors = <String, String>{};
    final cleanName = name.trim();
    final cleanLocation = _blankToNull(location);
    final cleanDescription = _blankToNull(description);

    if (cleanName.isEmpty) {
      errors['name'] = 'Farm name is required.';
    } else if (cleanName.length > maxNameLength) {
      errors['name'] = 'Farm name must be $maxNameLength characters or fewer.';
    }
    if (cleanLocation != null && cleanLocation.length > maxLocationLength) {
      errors['location'] =
          'Location must be $maxLocationLength characters or fewer.';
    }
    if (cleanDescription != null &&
        cleanDescription.length > maxDescriptionLength) {
      errors['description'] =
          'Description must be $maxDescriptionLength characters or fewer.';
    }
    if (errors.isNotEmpty) {
      throw ValidationException(errors);
    }
    return FarmDraft(
      name: cleanName,
      location: cleanLocation,
      description: cleanDescription,
    );
  }

  static String? _blankToNull(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }
}
