import 'package:flutter/material.dart';
import 'package:get/get_state_manager/get_state_manager.dart';
import '../../controllers/wizard_controller.dart';

/// Financial Configuration screen - Step 4 of the 8-step App Setup Wizard.
/// Currency selection, fiscal year, and payment methods.
class FinancialConfigurationStep extends GetView<WizardController> {
  FinancialConfigurationStep({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<WizardController>();
    final paymentMethods = <String>['cash', 'mobile', 'bank', 'credit'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Financial Configuration'),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Step progress
            _StepProgressIndicator(currentStep: 4, totalSteps: 8),
            const Divider(height: 1),
            const SizedBox(height: 16),
            const Text(
              'Configure your financial settings.',
              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
            ),
            const Spacer(),
            // Currency Selection
            _buildCurrencySection(context, controller),
            const SizedBox(height: 24),
            // Fiscal Year
            _buildFiscalYearSection(context, controller),
            const SizedBox(height: 24),
            // Payment Methods
            _buildPaymentMethodsSection(context, controller, paymentMethods),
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

  Widget _buildCurrencySection(
      BuildContext context, WizardController controller) {
    final currency = controller.financialConfiguration.value?.currency;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Currency',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          decoration: const InputDecoration(
            labelText: 'Select Currency',
            border: OutlineInputBorder(),
          ),
          value: currency,
          items: const [
            DropdownMenuItem(value: 'NPR', child: Text('Nepalese Rupee (NPR)')),
            DropdownMenuItem(value: 'USD', child: Text('US Dollar (USD)')),
            DropdownMenuItem(value: 'EUR', child: Text('Euro (EUR)')),
          ],
          onChanged: (value) {
            controller.updateFinancialConfiguration(
              controller.financialConfiguration.value?.copyWith(
                currency: value,
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildFiscalYearSection(
      BuildContext context, WizardController controller) {
    final fc = controller.financialConfiguration.value;
    final startYear = fc?.fiscalYearStart ?? DateTime.now().year;
    final endYear = fc?.fiscalYearEnd ?? DateTime.now().year + 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Fiscal Year',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Row(
          children: const [
            Expanded(
              child: Text('Start year:'),
            ),
            Expanded(
              child: Text('End year:'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: Expanded(
            child: DropdownButtonFormField<int>(
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Start year',
              ),
              value: startYear,
              rangeStart: 2000,
              rangeEnd: DateTime.now().year + 5,
              onChanged: (value) {
                controller.updateFinancialConfiguration(
                  fc!.copyWith(fiscalYearStart: value!),
                );
              },
            ),
          ),
          Expanded(
            child: DropdownButtonFormField<int>(
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'End year',
              ),
              value: endYear,
              rangeStart: DateTime.now().year,
              rangeEnd: DateTime.now().year + 10,
              onChanged: (value) {
                controller.updateFinancialConfiguration(
                  fc!.copyWith(fiscalYearEnd: value!),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentMethodsSection(
      BuildContext context, WizardController controller,
      List<String> paymentMethods) {
    final selectedMethods =
        controller.financialConfiguration.value?.paymentMethods ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Payment Methods',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: paymentMethods.map((method) {
            final isSelected = selectedMethods.contains(method);
            return ChoiceChip(
              label: Text(method[0].toUpperCase() + method.substring(1)),
              selected: isSelected,
              onSelected: (selected) {
                final current = List<String>.from(selectedMethods);
                if (selected) {
                  current.add(method);
                } else {
                  current.remove(method);
                }
                controller.updateFinancialConfiguration(
                  controller.financialConfiguration.value!.copyWith(
                    paymentMethods: current,
                  ),
                );
              },
              selectedColor: Colors.green[100],
              checkmarkColor: Colors.green,
            );
          }).toList(),
        ),
      ],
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