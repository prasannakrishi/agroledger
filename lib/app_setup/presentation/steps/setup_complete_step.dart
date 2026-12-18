import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../wizard_controller.dart';

/// Setup Complete screen - Step 7 of the 8-step App Setup Wizard.
/// Displays completion confirmation and navigates to dashboard.
class SetupCompleteStep extends StatelessWidget {
  final WizardController? controller;

  const SetupCompleteStep({super.key, this.controller});

  @override
  Widget build(BuildContext context) {
    final controller = this.controller ?? Get.find<WizardController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Setup Complete'),
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Success icon
            const Icon(
              Icons.check_circle,
              size: 100,
              color: Colors.green,
            ),
            const SizedBox(height: 32),
            // Completion message
            const Text(
              'Congratulations!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Your AgroLedger account has been successfully set up.',
              style: TextStyle(fontSize: 16, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            // Summary of what was configured
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 40),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _CompletionItem(
                    icon: Icons.nature,
                    label: 'Workspace Type',
                    value:
                        controller.workspaceType.value.replaceAll('_', ' '),
                  ),
                  _CompletionItem(
                    icon: Icons.grass,
                    label: 'Activities',
                    value:
                        '${controller.selectedActivities.length} selected',
                  ),
                  _CompletionItem(
                    icon: Icons.square_foot,
                    label: 'Farm Area',
                    value:
                        '${controller.areaConfiguration.value?.totalArea.value} '
                            '${controller.areaConfiguration.value?.totalArea.unit}',
                  ),
                  _CompletionItem(
                    icon: Icons.monetization_on,
                    label: 'Currency',
                    value: controller.financialConfiguration.value?.currency ??
                        'Not set',
                  ),
                  _CompletionItem(
                    icon: Icons.access_time,
                    label: 'Time Zone',
                    value: controller.regionalPreferences.value?.timeZone ??
                        'Not set',
                  ),
                ],
              ),
            ),
            const Spacer(),
            // Finish button - returns to dashboard
            ElevatedButton.icon(
              onPressed: () {
                // Navigate to dashboard / home screen
                // In full implementation, would use Get.offNamed or similar
                controller.completeWizard();
              },
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Go to Dashboard'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _CompletionItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _CompletionItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.green[700]),
          const SizedBox(width: 8),
          Expanded(child: Text(label)),
          const Spacer(),
          Text(value, style: const TextStyle(fontFamily: 'monospace')),
        ],
      ),
    );
  }
}