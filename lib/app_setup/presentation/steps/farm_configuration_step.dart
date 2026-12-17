import 'package:flutter/material.dart';
import 'package:get/get_state_manager/get_state_manager.dart';
import '../../controllers/wizard_controller.dart';
import '../../domain/entities/measurement.dart';
import '../../data/datasources/measurement_local_datasource.dart';

/// Farm Configuration screen - Step 3 of the 8-step App Setup Wizard.
/// Activity-driven form: shows relevant configuration based on selected activities.
/// Includes area configuration with Nepal-relevant measurement units.
class FarmConfigurationStep extends GetView<WizardController> {
  FarmConfigurationStep({super.key});

  final MeasurementLocalDataSource _measurementDataSource =
      MeasurementLocalDataSource();

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<WizardController>();
    final availableUnits =
        _measurementDataSource.getLandAreaUnits();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Farm Configuration'),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Step progress
              _StepProgressIndicator(currentStep: 3, totalSteps: 8),
              const Divider(height: 1),
              const SizedBox(height: 16),
              // Instruction text
              const Text(
                'Configure your farm settings based on the activities selected above.',
                style: TextStyle(fontSize: 14, color: Colors.grey[700]),
              ),
              const SizedBox(height: 24),
              // Total Area Configuration
              _buildTotalAreaSection(context, controller, availableUnits),
              const SizedBox(height: 24),
              // Location Configuration
              _buildLocationSection(context, controller),
              const SizedBox(height: 24),
              // Crop Configuration (activity-driven)
              _buildCropConfiguration(context, controller),
              const SizedBox(height: 24),
              // Navigation
              _NavigationButtons(
                onPrevious: controller.previousStep,
                onNext: controller.nextStep,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTotalAreaSection(
      BuildContext context, WizardController controller,
      [List<String>? availableUnits]) {
    final areaConfig = controller.areaConfiguration.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children [
        const Text(
          'Total Farm Area',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (areaConfig == null) ...[
          // Select area and unit
          DropdownButtonFormField<String>(
            decoration: const InputDecoration(
              labelText: 'Total Area',
              border: OutlineInputBorder(),
            ),
            hint: const Text('Select area value'),
            value: areaConfig?.totalArea.unit,
            items: availableUnits!.map((unit) {
              final label = _measurementDataSource.getUnitLabel(unit);
              return DropdownMenuItem(
                value: unit,
                child: Text('$label'),
              );
            }).toList(),
            onChanged: (value) {
              // In full implementation, would update the area config
            },
          ),
          const SizedBox(height: 8),
          // Numeric input for area value
          TextFormField(
            decoration: const InputDecoration(
              labelText: 'Area Value',
              border: OutlineInputBorder(),
              hintText: 'e.g. 5',
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (value) {
              // Would update area config
            },
          ),
        ] else ...[
          // Display current selection
          Row(
            children: [
              Text(
                '${areaConfig.totalArea.value} ',
                style: const TextStyle(fontSize: 14),
              ),
              Text(
                _measurementDataSource.getUnitLabel(areaConfig.totalArea.unit),
                style: const TextStyle(fontSize: 14),
              ),
              const Spacer(),
              const Icon(Icons.check_circle, color: Colors.green),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildLocationSection(BuildContext context, WizardController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Text(
          'Farm Location',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 8),
        // Province/District/Municipality selection would go here
        // Using the address repository for Nepal administrative divisions
        Text('Location selection using Nepal address hierarchy'),
      ],
    );
  }

  Widget _buildCropConfiguration(
      BuildContext context, WizardController controller) {
    // Show activity-specific configuration based on selected activities
    final selected = controller.selectedActivities;

    if (selected.isEmpty) {
      return const Text('No activities selected.');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Activity-Specific Configuration',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...selected.map((activity) {
          return _ActivityConfigCard(activity: activity);
        }),
      ],
    );
  }
}

class _ActivityConfigCard extends StatelessWidget {
  final Activity activity;

  const _ActivityConfigCard({required this.activity});

  @override
  Widget build(BuildContext context) {
    final unitLabel =
        activity.measurementUnit != null
            ? '(${activity.measurementUnit})'
            : '';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _getActivityIcon(activity.id),
                  size: 20,
                  color: Colors.green[700],
                ),
                const SizedBox(width: 8),
                Text(
                  activity.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Configurable fields for $unitLabel',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            // Placeholder for activity-specific config UI
            const Text(
              'No additional configuration required for this activity type.',
              style: TextStyle(fontStyle: Italic, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getActivityIcon(String activityId) {
    switch (activityId) {
      case 'crop':
        return Icons.grass;
      case 'livestock':
        return Icons.pets;
      case 'dairy':
        return Icons.food;
      case 'aquaculture':
        return Icons.water;
      case 'horticulture':
        return Icons.flower;
      case 'agricultural_services':
        return Icons.build;
      case 'other':
        return Icons.question_mark;
      default:
        return Icons.info;
    }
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
          if (/* step > 0 */) ...[
            TextButton(
              onPressed: onPrevious,
              child: const Text('Back'),
            ),
          ],
          ElevatedButton(
            onPressed: onNext,
            child: const Text('Next'),
          ),
        ],
      ),
    );
  }
}