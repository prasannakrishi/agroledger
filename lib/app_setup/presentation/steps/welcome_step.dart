import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../wizard_controller.dart';

/// Welcome screen - Step 0 of the 8-step App Setup Wizard.
/// Displays the greeting and introductory text for the setup flow.
class WelcomeStep extends StatelessWidget {
  final WizardController? controller;

  const WelcomeStep({super.key, this.controller});

  @override
  Widget build(BuildContext context) {
    final ctrl = controller ?? Get.find<WizardController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Welcome'),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.grass,
              size: 80,
              color: Colors.green,
            ),
            const SizedBox(height: 32),
            const Text(
              'AgroLedger Setup Wizard',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            const Text(
              'Welcome to AgroLedger! Let\'s get your farm or organization set up. '
              'This wizard will guide you through 8 steps to configure your account.',
              style: TextStyle(fontSize: 16, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: ctrl.nextStep,
              child: const Text('Get Started'),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}