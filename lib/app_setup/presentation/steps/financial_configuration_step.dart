import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../wizard_controller.dart';
import 'step_progress_indicator.dart';

/// Financial Configuration screen - Step 4 of the 8-step App Setup Wizard.
/// Currency selection, fiscal year, and payment methods.
class FinancialConfigurationStep extends StatelessWidget {
  final WizardController? controller;

  const FinancialConfigurationStep({super.key, this.controller});

  @override
  Widget build(BuildContext context) {
    final ctrl = controller ?? Get.find<WizardController>();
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
            const StepProgressIndicator(currentStep: 4, totalSteps: 8),
            const Divider(height: 1),
            const SizedBox(height: 16),
            const Text(
              'Configure your financial settings.',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const Spacer(),
            // Currency Selection
            _buildCurrencySection(ctrl),
            const SizedBox(height: 24),
            // Fiscal Year
            _buildFiscalYearSection(ctrl),
            const SizedBox(height: 24),
            // Payment Methods
            _buildPaymentMethodsSection(ctrl, paymentMethods),
            const Spacer(),
            // Navigation
            _NavigationButtons(
              onPrevious: ctrl.previousStep,
              onNext: ctrl.nextStep,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrencySection(WizardController ctrl) {
    final currency = ctrl.financialConfiguration.value?.currency;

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
          initialValue: currency ?? 'NPR',
          items: const [
            DropdownMenuItem(value: 'NPR', child: Text('Nepalese Rupee (NPR)')),
            DropdownMenuItem(value: 'USD', child: Text('US Dollar (USD)')),
            DropdownMenuItem(value: 'EUR', child: Text('Euro (EUR)')),
          ],
          onChanged: (value) {
            ctrl.updateFinancialConfiguration(
              ctrl.financialConfiguration.value?.copyWith(
                currency: value,
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildFiscalYearSection(WizardController ctrl) {
    final fc = ctrl.financialConfiguration.value;
    final startYear = fc?.fiscalYearStart?.year ?? DateTime.now().year;
    final endYear = fc?.fiscalYearEnd?.year ?? DateTime.now().year + 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Fiscal Year',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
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
          children: [
            Expanded(
              child: DropdownButtonFormField<int>(
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Start year',
                ),
                initialValue: startYear,
                items: List.generate(
                  DateTime.now().year + 5 - 2000 + 1,
                  (i) => DropdownMenuItem(
                    value: 2000 + i,
                    child: Text('${2000 + i}'),
                  ),
                ),
                onChanged: (value) {
                  if (value == null || fc == null) return;
                  final newEndYear = fc.fiscalYearEnd?.year ?? value + 1;
                  ctrl.updateFinancialConfiguration(
                    fc.copyWith(
                      fiscalYearStart: DateTime(value),
                      fiscalYearEnd: DateTime(newEndYear),
                    ),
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
                initialValue: endYear,
                items: List.generate(
                  10,
                  (i) => DropdownMenuItem(
                    value: DateTime.now().year + i,
                    child: Text('${DateTime.now().year + i}'),
                  ),
                ),
                onChanged: (value) {
                  if (value == null || fc == null) return;
                  final newStartYear = fc.fiscalYearStart?.year ?? value - 1;
                  ctrl.updateFinancialConfiguration(
                    fc.copyWith(
                      fiscalYearStart: DateTime(newStartYear),
                      fiscalYearEnd: DateTime(value),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPaymentMethodsSection(
      WizardController ctrl, List<String> paymentMethods) {
    final selectedMethods =
        ctrl.financialConfiguration.value?.paymentMethods ?? [];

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
                ctrl.updateFinancialConfiguration(
                  ctrl.financialConfiguration.value!.copyWith(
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