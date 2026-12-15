import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../shared/widgets/error_view.dart';
import 'bootstrap_controller.dart';

class SplashPage extends GetView<BootstrapController> {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Obx(() {
          if (controller.status.value == BootstrapStatus.failed) {
            return ErrorView(
              title: 'splash.error.title'.tr,
              message: controller.errorMessage.value ?? '',
              onRetry: controller.initialize,
            );
          }
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.agriculture, size: 72, color: theme.colorScheme.primary),
                const SizedBox(height: 12),
                Text('app.name'.tr, style: theme.textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text('app.tagline'.tr, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 32),
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text('splash.loading'.tr),
              ],
            ),
          );
        }),
      ),
    );
  }
}
