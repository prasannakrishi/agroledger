import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../wizard_controller.dart';
import 'step_progress_indicator.dart';
import '../../domain/entities/activity.dart';
import '../../data/datasources/activity_local_datasource.dart';

/// Activity Selection screen - Step 2 of the 8-step App Setup Wizard.
/// Multi-select grid of agricultural activities organized by category.
class ActivitySelectionStep extends StatelessWidget {
  final WizardController? controller;
  final ActivityLocalDataSource _activityDataSource = ActivityLocalDataSource();

  ActivitySelectionStep({super.key, this.controller});

  @override
  Widget build(BuildContext context) {
    final ctrl = controller ?? Get.find<WizardController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Agricultural Activities'),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          // Step progress indicator
          const StepProgressIndicator(currentStep: 2, totalSteps: 8),
          const Divider(height: 1),
          Expanded(
            child: FutureBuilder<List<Activity>>(
              future: _activityDataSource.getAllActivities(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No activities found.'));
                }

                final activities = snapshot.data!;
                // Group by category
                final categories = <String, List<Activity>>{};
                for (final activity in activities) {
                  final cat = activity.category ?? 'other';
                  if (categories[cat] == null) {
                    categories[cat] = [];
                  }
                  categories[cat]!.add(activity);
                }

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: categories.keys.map((category) {
                    final actList = categories[category]!;
                    return _CategorySection(
                      category: category,
                      activities: actList,
                      controller: ctrl,
                    );
                  }).toList(),
                );
              },
            ),
          ),
          // Navigation buttons
          _NavigationButtons(
            onPrevious: ctrl.previousStep,
            onNext: ctrl.nextStep,
          ),
        ],
      ),
    );
  }
}

class _CategorySection extends StatelessWidget {
  final String category;
  final List<Activity> activities;
  final WizardController controller;

  const _CategorySection({
    required this.category,
    required this.activities,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            category,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
          const SizedBox(height: 8),
          ...activities.map((activity) => _ActivityCheckbox(activity: activity, controller: controller)),
        ],
      ),
    );
  }
}

class _ActivityCheckbox extends StatelessWidget {
  final Activity activity;
  final WizardController controller;

  const _ActivityCheckbox({required this.activity, required this.controller});

  @override
  Widget build(BuildContext context) {
    final isSelected =
        controller.selectedActivities.any((a) => a.id == activity.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => controller.toggleActivity(activity),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.green[100] : Colors.white,
                  border: Border(
                    bottom: BorderSide(
                      color: isSelected ? Colors.green : Colors.grey[300]!,
                      width: 2,
                    ),
                  ),
                ),
                child: Text(
                  activity.name,
                  style: TextStyle(
                    fontSize: 13,
                    color: isSelected ? Colors.green : Colors.black87,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            ),
          ),
          // Show unit info if applicable
          if (activity.measurementUnit != null)
            Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: Text(
                '(${activity.measurementUnit})',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey[600],
                ),
              ),
            ),
          const SizedBox(width: 4),
          Icon(
            isSelected ? Icons.check_box : Icons.check_box_outline_blank,
            color: isSelected ? Colors.green : Colors.grey,
            size: 20,
          ),
        ],
      ),
    );
  }
}

class _NavigationButtons extends StatelessWidget {
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const _NavigationButtons({
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey[100],
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TextButton(
            onPressed: onPrevious,
            child: const Text('Back'),
          ),
          ElevatedButton(
            onPressed: onNext,
            child: const Text('Next'),
          ),
        ],
      ),
    );
  }
}