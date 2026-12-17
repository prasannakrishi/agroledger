import 'package:flutter/material.dart';
import 'package:get/get_state_manager/get_state_manager.dart';

/// Step progress indicator showing the current step out of total steps.
/// Used across all wizard screens to show progress.
class _StepProgressIndicator extends StatelessWidget;
final int currentStep;
final int totalSteps;

const _StepProgressIndicator({
  required this.currentStep,
  required this.totalSteps,
});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(totalSteps, (index) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: index < currentStep
                    ? Colors.green
                    : index == currentStep
                        ? Colors.green[300]
                        : Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        );
      }),
    );
  }
}