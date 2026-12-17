import '../../domain/entities/setup_workspace.dart';
import '../../domain/validation/activity_validator.dart';

/// Validates the complete setup workspace entity.
class WorkspaceValidator {
  /// Validate the complete workspace after all setup steps.
  static String? validate(SetupWorkspace workspace) {
    // Validate at least one activity selected
    final activityError = ActivityValidator.validateAtLeastOneSelected(
      workspace.selectedActivities,
    );
    if (activityError != null) return activityError;

    // Validate total area if required
    if (workspace.areaConfiguration != null) {
      final areaError = ActivityValidator.validateTotalAreaIfRequired(
        workspace.selectedActivities,
        workspace.areaConfiguration!.totalArea,
      );
      if (areaError != null) return areaError;
    }

    // Validate financial configuration if present
    if (workspace.financialConfiguration != null) {
      final fc = workspace.financialConfiguration!;
      if (fc.currency?.isEmpty ?? true) {
        return 'Currency must be selected.';
      }
      // Validate fiscal year if enabled
      if (fc.fiscalYearStart != null && fc.fiscalYearEnd != null) {
        if (fc.fiscalYearStart!.isAfter(fc.fiscalYearEnd!)) {
          return 'Fiscal year end date must be after start date.';
        }
      }
      // Validate payment methods
      if (fc.paymentMethods.isEmpty) {
        return 'At least one payment method must be selected.';
      }
    }

    // Validate regional preferences
    if (workspace.regionalPreferences != null) {
      final rp = workspace.regionalPreferences!;
      if (rp.timeZone.isEmpty) {
        return 'Time zone must be set.';
      }
    }

    return null;
  }
}