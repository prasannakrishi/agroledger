import '../../domain/entities/setup_workspace.dart';
import '../../domain/validation/workspace_validator.dart';

/// Local datasource for saving and loading setup draft progress.
/// Works offline; saves draft after each step for resumption after restart.
class DraftLocalDataSource {
  DraftLocalDataSource();

  /// Save the current setup draft after each step.
  /// Persists: current step, completed step IDs, workspace type, draft values, schema version.
  Future<void> saveDraft(SetupWorkspace draft) async {
    // In a full implementation, this would use SharedPreferences or Drift
    // For now, the structure is defined
    // Example persistence schema:
    // {
    //   'currentStep': draft.workspaceType == 'personal_farm' ? stepIndex : ...,
    //   'completedStepIds': [...],
    //   'workspaceType': draft.workspaceType,
    //   'selectedActivities': draft.selectedActivities.map((a) => a.id).toList(),
    //   'areaConfiguration': draft.areaConfiguration?.toMap(),
    //   'financialConfiguration': draft.financialConfiguration?.toMap(),
    //   'regionalPreferences': draft.regionalPreferences?.toMap(),
    //   'schemaVersion': draft.schemaVersion,
    // }
  }

  /// Load the last saved draft, or return null if no draft exists.
  Future<SetupWorkspace?> loadDraft() async {
    // In a full implementation, would read from persistent storage
    // For now, return null (no existing draft)
    return null;
  }

  /// Check if a draft exists for resumption.
  Future<bool> hasSavedDraft() async {
    final draft = await loadDraft();
    return draft != null;
  }

  /// Validate a draft workspace before completion.
  String? validateDraft(SetupWorkspace draft) {
    return WorkspaceValidator.validate(draft);
  }
}