import '../../domain/entities/activity.dart';
import '../../domain/repositories/activity_repository.dart';
import '../datasources/activity_local_datasource.dart';

/// Implementation of ActivityRepository using local data sources.
/// Offline-first: all catalogue data is bundled locally and works without network.
class ActivityRepositoryImpl implements ActivityRepository {
  ActivityRepositoryImpl({ActivityLocalDataSource? dataSource})
      : _dataSource = dataSource ?? ActivityLocalDataSource();

  final ActivityLocalDataSource _dataSource;

  @override
  Future<List<Activity>> getAllActivities() async {
    return _dataSource.getAllActivities();
  }

  @override
  Future<List<String>> getActivityIdsByCategory(String category) async {
    return _dataSource.getActivityIdsByCategory(category);
  }

  @override
  Future<bool> hasSelectedActivities() async {
    return _dataSource.hasSelectedActivities();
  }

  @override
  ActivityEntity? getActivityEntity(String activityId) {
    return _dataSource.getActivityEntity(activityId);
  }

  @override
  Future<List<String>> getSelectedActivityIds() async {
    return _dataSource.getSelectedActivityIds();
  }

  @override
  Future<Activity> toggleActivity(String activityId) async {
    return _dataSource.toggleActivity(activityId);
  }

  @override
  String get catalogueVersion => _dataSource.catalogueVersion;
}