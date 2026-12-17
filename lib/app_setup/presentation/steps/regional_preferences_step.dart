import 'package:flutter/material.dart';
import 'package:get/get_state_manager/get_state_manager.dart';
import '../../controllers/wizard_controller.dart';

/// Regional Preferences screen - Step 5 of the 8-step App Setup Wizard.
/// Language, time zone, and regional settings for Nepal.
class RegionalPreferencesStep extends GetView<WizardController> {
  RegionalPreferencesStep({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<WizardController>();
    // Nepal locales - Nepali and English
    final locales = ['en', 'ne'];
    // Time zones relevant to Nepal/Asia region
    final timeZones = ['Asia/Kathmandu', 'Asia/Kolkata', 'Asia/Dhaka', 'UTC'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Regional Preferences'),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Step progress
            _StepProgressIndicator(currentStep: 5, totalSteps: 8),
            const Divider(height: 1),
            const SizedBox(height: 16),
            const Text(
              'Set your regional and language preferences.',
              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
            ),
            const Spacer(),
            // Language Selection
            _buildLanguageSection(context, locales, controller),
            const SizedBox(height: 24),
            // Time Zone Selection
            _buildTimeZoneSection(context, timeZones, controller),
            const Spacer(),
            // Navigation
            _NavigationButtons(
              onPrevious: controller.previousStep,
              onNext: controller.nextStep,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageSection(
      BuildContext context, List<String> locales, WizardController controller) {
    final selectedLocale =
        controller.regionalPreferences.value?.locale ?? 'en';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Language',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          decoration: const InputDecoration(
            labelText: 'Language',
            border: OutlineInputBorder(),
          ),
          value: selectedLocale,
          items: locales.map((locale) {
            final label = locale == 'ne' ? 'Nepali (नेपाली)' : 'English';
            return DropdownMenuItem(
              value: locale,
              child: Text(label),
            );
          }).toList(),
          onChanged: (value) {
            controller.updateRegionalPreferences(
              controller.regionalPreferences.value!.copyWith(
                locale: value,
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildTimeZoneSection(
      BuildContext context, List<String> timeZones, WizardController controller) {
    final selectedTimeZone =
        controller.regionalPreferences.value?.timeZone ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Time Zone',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          decoration: const InputDecoration(
            labelText: 'Time Zone',
            border: OutlineInputBorder(),
          ),
          value: selectedTimeZone.isNotEmpty ? selectedTimeZone : null,
          items: timeZones.map((tz) {
            final label = _getTimeZoneLabel(tz);
            return DropdownMenuItem(
              value: tz,
              child: Text(label),
            );
          }).toList(),
          onChanged: (value) {
            controller.updateRegionalPreferences(
              controller.regionalPreferences.value!.copyWith(
                timeZone: value ?? '',
              ),
            );
          },
        ),
      ],
    );
  }

  String _getTimeZoneLabel(String tz) {
    switch (tz) {
      case 'Asia/Kathmandu':
        return 'Kathmandu (Nepal) - UTC+5:45';
      case 'Asia/Kolkata':
        return 'Kolkata (India) - UTC+5:30';
      case 'Asia/Dhaka':
        return 'Dhaka (Bangladesh) - UTC+6:00';
      case 'UTC':
        return 'Coordinated Universal Time (UTC)';
      default:
        return tz;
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