import 'package:flutter/material.dart';
import 'package:get/get_state_manager/get_state_manager.dart';
import '../../controllers/wizard_controller.dart';

/// Review & Confirmation screen - Step 6 of the 8-step App Setup Wizard.
/// Summary of all selections before final submission.
class ReviewConfirmationStep extends GetView<WizardController> {
  ReviewConfirmationStep({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<WizardController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Review & Confirm'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Step progress
            _StepProgressIndicator(currentStep: 6, totalSteps: 8),
            const Divider(height: 1),
            const SizedBox(height: 16),
            const Text(
              'Please review your selections below. You can still go back to make changes.',
              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
            ),
            const SizedBox(height: 24),
            // Summary cards for each step
            _SummaryCard(
              title: 'Workspace Type',
              value: controller.workspaceType.value.isNotEmpty
                  ? controller.workspaceType.value.replaceAll('_', ' ')
                  : 'Not selected',
            ),
            const SizedBox(height: 12),
            _SummaryCard(
              title: 'Selected Activities',
              value: controller.selectedActivities.isNotEmpty
                  ? '${controller.selectedActivities.length} activity${controller.selectedActivities.length > 1 ? 's' : ''} selected'
                  : 'No activities selected',
            ),
            const SizedBox(height: 12),
            _SummaryCard(
              title: 'Farm Area',
              value: controller.areaConfiguration.value != null
                  ? '${controller.areaConfiguration.value!.totalArea.value} '
                      '${controller
                          .areaConfiguration.value!.totalArea.unit}'
                  : 'Not configured',
            ),
            const SizedBox(height: 12),
            _SummaryCard(
              title: 'Currency',
              value: controller.financialConfiguration.value?.currency ??
                  'Not selected',
            ),
            const SizedBox(height: 12),
            _SummaryCard(
              title: 'Payment Methods',
              value: controller.financialConfiguration.value?.paymentMethods.isNotEmpty ??
                      false
                  ? '${controller.financialConfiguration.value!.paymentMethods.length} method${controller.financialConfiguration.value!.paymentMethods.length > 1 ? 's' : ''} selected'
                  : 'Not selected',
            ),
            const SizedBox(height: 12),
            _SummaryCard(
              title: 'Time Zone',
              value: controller.regionalPreferences.value?.timeZone.isNotEmpty ??
                      false
                  ? controller.regionalPreferences.value!.timeZone
                  : 'Not set',
            ),
            const SizedBox(height: 24),
            // Navigation buttons
            _NavigationButtons(
              onPrevious: controller.previousStep,
              onNext: controller.completeWizard,
              isFinalStep: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget;
final String title;
final String value;

const _SummaryCard({
  required this.title,
  required this.value,
});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavigationButtons extends StatelessWidget;
final VoidCallback onPrevious;
final VoidCallback onNext;
final bool isFinalStep;

const _NavigationButtons({
  required this.onPrevious,
  required this.onNext,
  required this.isFinalStep,
});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey[100],
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (!isFinalStep && /* step > 0 */) ...[
            TextButton(
              onPressed: onPrevious,
              child: const Text('Back'),
            ),
          ],
          ElevatedButton(
            onPressed: onNext,
            child: isFinalStep ? const Text('Complete Setup') : const Text('Next'),
          ),
        ],
      ),
    );
  }
}