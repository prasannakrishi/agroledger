import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../wizard_controller.dart';

/// Workspace Type screen - Step 1 of the 8-step App Setup Wizard.
/// Lets the user choose between Personal Farm or Organization.
class WorkspaceTypeStep extends StatelessWidget {
  final WizardController? controller;

  const WorkspaceTypeStep({super.key, this.controller});

  @override
  Widget build(BuildContext context) {
    final ctrl = controller ?? Get.find<WizardController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workspace Type'),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'What type of workspace are you setting up?',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            _WorkspaceOptionCard(
              icon: Icons.person,
              title: 'Personal Farm',
              description: 'For individual farming operations',
              value: 'personal_farm',
              controller: ctrl,
            ),
            const SizedBox(height: 16),
            _WorkspaceOptionCard(
              icon: Icons.business,
              title: 'Organization',
              description: 'For farms, cooperatives, or agribusinesses',
              value: 'organization',
              controller: ctrl,
            ),
          ],
        ),
      ),
    );
  }
}

class _WorkspaceOptionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String value;
  final WizardController controller;

  const _WorkspaceOptionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.value,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = controller.workspaceType.value == value;

    return GestureDetector(
      onTap: () => controller.setWorkspaceType(value),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? Colors.green : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 40, color: isSelected ? Colors.green : Colors.grey),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.green : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]!),
                  ),
                ],
              ),
            ),
            Icon(Icons.check_circle,
                color: isSelected ? Colors.green : Colors.grey),
          ],
        ),
      ),
    );
  }
}