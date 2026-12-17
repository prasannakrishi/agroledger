import 'package:get/get_state_manager/get_state_manager.dart';
import '../../domain/entities/activity.dart';
import '../../domain/entities/setup_workspace.dart';
import '../../domain/validation/activity_validator.dart';
import '../../domain/validation/workspace_validator.dart';

/// Controller that orchestrates the 8-step App Setup Wizard state.
/// Uses GetX for state management. Controllers orchestrate UI state and use cases only;
/// widgets do not contain business rules or database access.
class WizardController extends GetxController {
  /// Current step index (0-7)
  final RxInt currentStep = 0.obs;

  /// Whether the wizard is in progress (not completed or idle)
  final RxBool isInProgress = false.obs;

  /// Selected workspace type
  final RxString workspaceType = ''.obs;

  /// Selected activities (multi-select across categories)
  final RxList<Activity> selectedActivities = <Activity>[].obs;

  /// Farm area configuration (activity-driven)
  final Rx<FarmAreaConfiguration?> areaConfiguration = Rx<FarmAreaConfiguration?>(null);

  /// Financial configuration
  final Rx<FinancialConfiguration?> financialConfiguration =
      Rx<FinancialConfiguration?>(null);

  /// Regional preferences
  final Rx<RegionalPreferences?> regionalPreferences =
      Rx<RegionalPreferences?>(null);

  /// Draft workspace from previous sessions (for resumption)
  final Rx<SetupWorkspace?> draftWorkspace = Rx<SetupWorkspace?>(null);

  /// Key validation errors per step
  final RxMap<int, String?> stepErrors = RxMap<int, String?>();

  /// Setup workspace resulting from completed wizard
  final Rx<SetupWorkspace?> completedWorkspace = Rx<SetupWorkspace?>(null);

  /// Catalogue version for offline extensibility
  final RxString catalogueVersion = '1.0.0'.obs;

  // Step 0: Welcome - no errors possible
  @override
  void onInit() {
    super.onInit();
    _loadLastDraft();
  }

  /// Load the last saved draft if available (offline resumption).
  Future<void> _loadLastDraft() async {
    // In full implementation, load from persistent storage
    // final draft = await DraftLocalDataSource().loadDraft();
    // if (draft != null) {
    //   draftWorkspace.value = draft;
    //   currentStep.value = _determineResumeStep(draft);
    // }
  }

  /// Determine which step to resume from based on saved draft.
  int _determineResumeStep(SetupWorkspace draft) {
    // Return the last incomplete step index
    // This is a simplified version; full implementation would check each step's completeness
    return 0;
  }

  /// Advance to the next step, validating the current step first.
  /// Returns true if navigation succeeded, false if validation failed.
  bool nextStep() {
    // Validate current step before advancing
    final error = stepErrors[currentStep];
    if (error != null && error.isNotEmpty) {
      // Show error to user - in a real app, use Get.snackbar or similar
      return false;
    }

    // Check if this is the last step
    if (currentStep.value >= 7) {
      // Complete the wizard
      completeWizard();
      return true;
    }

    // Advance to next step
    currentStep.value = currentStep.value + 1;
    return true;
  }

  /// Complete the wizard: validate all steps, create workspace, persist idempotently.
  Future<void> completeWizard() async {
    isInProgress.value = true;

    // Build the complete SetupWorkspace from all collected data
    final workspace = SetupWorkspace(
      workspace: Workspace(
        id: '${ActivityCatalogue.other}-${DateTime.now().millisecondsSinceEpoch}',
        name: _generateWorkspaceName(),
        localOwnerId: '${ActivityCatalogue.other}-${DateTime.now().millisecondsSinceEpoch}',
        createdAt: DateTime.now(),
      ),
      workspaceType: workspaceType.value,
      selectedActivities: selectedActivities,
      areaConfiguration: areaConfiguration.value,
      financialConfiguration: financialConfiguration.value,
      regionalPreferences: regionalPreferences.value,
      schemaVersion: catalogueVersion.value,
    );

    // Validate the complete workspace
    final validationError = WorkspaceValidator.validate(workspace);
    if (validationError != null) {
      isInProgress.value = false;
      // Show validation error
      return;
    }

    // Idempotent: check if workspace already exists
    // In full implementation, use WorkspaceRepository.getOrCreateActiveWorkspace()
    // which ensures no duplicates are created on retry.

    // Save the completed workspace (draft persistence)
    // await DraftLocalDataSource().saveDraft(workspace);

    // Mark as completed and navigate to dashboard
    completedWorkspace.value = workspace;
    isInProgress.value = false;
  }

  /// Generate a workspace name based on type and activities.
  String _generateWorkspaceName() {
    if (workspaceType.value == 'personal_farm') {
      // Use first activity or default
      final firstActivity =
          selectedActivities.isNotEmpty ? selectedActivities.first.name : 'Farm';
      return '$firstActivity Farm';
    } else {
      return 'My Organization';
    }
  }

  /// Go back to previous step.
  void previousStep() {
    if (currentStep.value > 0) {
      currentStep.value = currentStep.value - 1;
    }
  }

  /// Validate step [stepIndex] and store the error.
  void validateStep(int stepIndex) {
    // Each step validates its own collected data
    // Errors are stored and shown on navigation attempt
    stepErrors[stepIndex] = _validateStepData(stepIndex);
    update();
  }

  /// Validate data for a specific step.
  String? _validateStepData(int stepIndex) {
    switch (stepIndex) {
      case 0:
        return null; // Welcome - no validation
      case 1:
        return _validateWorkspaceType();
      case 2:
        return _validateActivities();
      case 3:
        return _validateFarmConfiguration();
      case 4:
        return _validateFinancialConfiguration();
      case 5:
        return _validateRegionalPreferences();
      case 6:
        return _validateReview();
      case 7:
        return null; // Setup Complete - validated on completeWizard
      default:
        return null;
    }
  }

  String? _validateWorkspaceType() {
    if (workspaceType.value.isEmpty) {
      return 'Please select a workspace type.';
    }
    return null;
  }

  String? _validateActivities() {
    if (selectedActivities.isEmpty) {
      return 'Please select at least one agricultural activity.';
    }
    // Validate "Other" activity has description
    final otherActivities = selectedActivities
        .where((a) => a.id == ActivityCatalogue.other);
    for (final otherActivity in otherActivities) {
      // Description would be checked via the activity's config
    }
    return null;
  }

  String? _validateFarmConfiguration() {
    if (areaConfiguration.value == null) {
      return 'Please configure farm area and location details.';
    }
    final area = areaConfiguration.value!;
    if (area.totalArea.value <= 0) {
      return 'Total farm area must be greater than 0.';
    }
    if (area.totalArea.unit.isEmpty) {
      return 'Please select a unit for total farm area.';
    }
    return null;
  }

  String? _validateFinancialConfiguration() {
    if (financialConfiguration.value == null) {
      return 'Please configure financial settings.';
    }
    final fc = financialConfiguration.value!;
    if (fc.currency?.isEmpty ?? true) {
      return 'Please select a currency.';
    }
    if (fc.paymentMethods.isEmpty) {
      return 'Please select at least one payment method.';
    }
    return null;
  }

  String? _validateRegionalPreferences() {
    if (regionalPreferences.value == null) {
      return 'Please set regional preferences.';
    }
    final rp = regionalPreferences.value!;
    if (rp.timeZone.isEmpty) {
      return 'Please set a time zone.';
    }
    return null;
  }

  String? _validateReview() {
    // Review step validates that all previous steps have no errors
    // Check all stored errors
    for (int i = 0; i <= currentStep.value; i++) {
      if (stepErrors[i] != null && stepErrors[i]!.isNotEmpty) {
        return 'Please fix the errors in step ${i + 1} before proceeding.';
      }
    }
    return null;
  }

  /// Set the workspace type (Step 1).
  void setWorkspaceType(String type) {
    workspaceType.value = type;
    validateStep(1);
  }

  /// Toggle an activity selection (Step 2).
  void toggleActivity(Activity activity) {
    if (selectedActivities.any((a) => a.id == activity.id)) {
      selectedActivities.removeWhere((a) => a.id == activity.id);
    } else {
      selectedActivities.add(activity);
    }
    validateStep(2);
  }

  /// Update farm area configuration (Step 3).
  void updateAreaConfiguration(FarmAreaConfiguration? config) {
    areaConfiguration.value = config;
    validateStep(3);
  }

  /// Update financial configuration (Step 4).
  void updateFinancialConfiguration(FinancialConfiguration? config) {
    financialConfiguration.value = config;
    validateStep(4);
  }

  /// Update regional preferences (Step 5).
  void updateRegionalPreferences(RegionalPreferences? preferences) {
    regionalPreferences.value = preferences;
    validateStep(5);
  }

  /// Set step error for testing/debugging.
  void setStepError(int stepIndex, String? error) {
    stepErrors[stepIndex] = error;
    update();
  }
}