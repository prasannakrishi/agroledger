import '../../domain/entities/activity.dart';
import '../../domain/entities/measurement.dart';

/// Validates activity selections and their associated configuration.
class ActivityValidator {
  /// Validate that at least one activity is selected.
  static String? validateAtLeastOneSelected(List<Activity> activities) {
    if (activities.isEmpty || activities.every((a) => a.id == ActivityCatalogue.other && a.description?.isEmpty ?? true)) {
      return 'At least one agricultural activity must be selected.';
    }
    return null;
  }

  /// Validate that an activity description is provided for "Other".
  static String? validateOtherDescription(String? description) {
    if (description == null || description.trim().isEmpty) {
      return 'Please provide a description for the "Other" activity.';
    }
    if (description.trim().length < 3) {
      return 'Description must be at least 3 characters.';
    }
    return null;
  }

  /// Validate a measurement entry.
  static String? validateMeasurement(Measurement measurement) {
    if (measurement.value <= 0) {
      return 'Value must be greater than 0.';
    }
    if (measurement.unit.isEmpty) {
      return 'Unit is required for measurement.';
    }
    if (!UnitCatalogue.landAreaUnits.contains(measurement.unit) &&
        measurement.unit != UnitCatalogue.squareMetre) {
      // Allow other units in the future; currently only land area units are supported
      return 'Unsupported unit: ${measurement.unit}';
    }
    return null;
  }

  /// Validate that total area is provided if any activity requires it.
  static String? validateTotalAreaIfRequired(List<Activity> activities, Measurement? totalArea) {
    // Check if any selected activity requires total area
    final activitiesRequiringArea = activities.where((activity) {
      return activity.id != ActivityCatalogue.other; // Other may or may not require area
    }).toList();

    if (activitiesRequiringArea.isNotEmpty && totalArea == null) {
      return 'Total farm area is required when activities are selected.';
    }
    if (totalArea != null) {
      final validation = validateMeasurement(totalArea);
      if (validation != null) return validation;
    }
    return null;
  }
}