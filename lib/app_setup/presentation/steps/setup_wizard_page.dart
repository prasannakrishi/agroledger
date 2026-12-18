import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../wizard_controller.dart';
import 'welcome_step.dart';
import 'workspace_type_step.dart';
import 'activity_selection_step.dart';
import 'farm_configuration_step.dart';
import 'financial_configuration_step.dart';
import 'regional_preferences_step.dart';
import 'review_confirmation_step.dart';
import 'setup_complete_step.dart';

/// SetupWizardPage is the proper widget-based route for the App Setup Wizard.
/// It does NOT register WizardController as the page itself; instead, it
/// initializes the controller and returns the current step's view.
/// This avoids duplicate controller registration that would occur if we used
/// GetPage(page: () => WizardController()).
class SetupWizardPage extends StatelessWidget {
  const SetupWizardPage({super.key});

  @override
  Widget build(BuildContext context) {
    _initWizardController(context);

    return Obx(() {
      final controller = Get.find<WizardController>();
      return _buildStepView(controller.currentStep.value, controller);
    });
  }

  Widget _buildStepView(int step, WizardController controller) {
    switch (step) {
      case 0:
        return WelcomeStep(controller: controller);
      case 1:
        return WorkspaceTypeStep(controller: controller);
      case 2:
        return ActivitySelectionStep(controller: controller);
      case 3:
        return FarmConfigurationStep(controller: controller);
      case 4:
        return FinancialConfigurationStep(controller: controller);
      case 5:
        return RegionalPreferencesStep(controller: controller);
      case 6:
        return ReviewConfirmationStep(controller: controller);
      case 7:
        return SetupCompleteStep(controller: controller);
      default:
        return WelcomeStep(controller: controller);
    }
  }

  static void _initWizardController(BuildContext context) {
    if (!Get.isRegistered<WizardController>()) {
      Get.lazyPut(() => WizardController());
    }
  }
}