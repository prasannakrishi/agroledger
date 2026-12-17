import '../../domain/entities/activity.dart';
import '../../domain/repositories/activity_repository.dart';

/// Local activity catalogue data source that works offline.
/// Bundled catalogue IDs are stable and independent of translated labels.
class ActivityLocalDataSource implements ActivityRepository {
  ActivityLocalDataSource();

  @override
  Future<List<Activity>> getAllActivities() async {
    // Return activities from the catalogue definitions
    return ActivityCatalogue.all.map((id) => Activity(
      id: id,
      name: _getActivityName(id),
      category: _getActivityCategory(id),
    )).toList();
  }

  @override
  Future<List<String>> getActivityIdsByCategory(String category) async {
    return ActivityCatalogue.getIdsByCategory(category);
  }

  @override
  Future<bool> hasSelectedActivities() async {
    // Will be checked against stored preferences
    return false; // Placeholder - actual check against stored data
  }

  @override
  ActivityEntity? getActivityEntity(String activityId) {
    switch (activityId) {
      case ActivityCatalogue.cropProduction:
        return CropActivityConfig(activityId: activityId);
      case ActivityCatalogue.livestock:
        return LivestockActivityConfig(activityId: activityId);
      case ActivityCatalogue.dairyPoultry:
        return DairyActivityConfig(activityId: activityId);
      case ActivityCatalogue.aquaculture:
        return AquacultureActivityConfig(activityId: activityId);
      case ActivityCatalogue.horticultureNursery:
        return HorticultureNurseryActivityConfig(activityId: activityId);
      case ActivityCatalogue.agriculturalServices:
        return AgriculturalServicesActivityConfig(activityId: activityId);
      case ActivityCatalogue.other:
        return OtherActivityConfig(activityId: activityId, description: '');
      default:
        return null;
    }
  }

  @override
  Future<List<String>> getSelectedActivityIds() async {
    // Will return stored selections
    return [];
  }

  @override
  Future<Activity> toggleActivity(String activityId) async {
    // Will be implemented with storage
    return Activity(
      id: activityId,
      name: _getActivityName(activityId),
      category: _getActivityCategory(activityId),
    );
  }

  @override
  String get catalogueVersion => '1.0.0';

  String _getActivityName(String id) {
    final names = {
      ActivityCatalogue.cropProduction: 'Crop Production',
      ActivityCatalogue.livestock: 'Livestock & Animal Husbandry',
      ActivityCatalogue.dairyPoultry: 'Dairy & Poultry',
      ActivityCatalogue.aquaculture: 'Aquaculture',
      ActivityCatalogue.horticultureNursery: 'Horticulture & Nursery',
      ActivityCatalogue.agriculturalServices: 'Agricultural Services',
      ActivityCatalogue.other: 'Other',
    };
    return names[id] ?? id;
  }

  String _getActivityCategory(String id) {
    final categories = {
      ActivityCatalogue.cropProduction: 'Crop Production',
      ActivityCatalogue.livestock: 'Livestock & Animal Husbandry',
      ActivityCatalogue.dairyPoultry: 'Dairy & Poultry',
      ActivityCatalogue.aquaculture: 'Aquaculture',
      ActivityCatalogue.horticultureNursery: 'Horticulture & Nursery',
      ActivityCatalogue.agriculturalServices: 'Agricultural Services',
      ActivityCatalogue.other: 'Other',
    };
    return categories[id] ?? id;
  }
}