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
                Image.asset(
                  'assets/branding/agroLedgerBanner.png',
                  width: 300,
                  fit: BoxFit.contain,
                ),
                //const SizedBox(height: 6),
                Text('app.tagline'.tr, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 12),
                Text('splash.loading'.tr),
                const SizedBox(height: 10),
                const CircularProgressIndicator(),

              ],
            ),
          );
        }),
      ),
    );
  }
}
