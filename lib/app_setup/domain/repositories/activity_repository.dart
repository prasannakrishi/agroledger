import '../../domain/entities/activity.dart';
import '../../domain/entities/activity_entity.dart';

abstract class ActivityRepository {
  /// Get all activity categories with their IDs.
  Future<List<Activity>> getAllActivities();

  /// Get activity IDs by category.
  Future<List<String>> getActivityIdsByCategory(String category);

  /// Check if at least one activity is selected (required for farm workspace).
  Future<bool> hasSelectedActivities();

  /// Get the activity entity for a given activity ID, if configured.
  ActivityEntity? getActivityEntity(String activityId);

  /// Get all selected activity IDs.
  Future<List<String>> getSelectedActivityIds();

  /// Toggle an activity selection.
  Future<Activity> toggleActivity(String activityId);

  /// Version of the activity catalogue (for offline extensibility).
  String get catalogueVersion;
}