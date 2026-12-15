import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes.dart';
import '../../domain/entities/workspace.dart';
import '../../shared/widgets/content_constraint.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/error_view.dart';
import '../farms/farm_list_controller.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.onOpenFarms});

  final VoidCallback onOpenFarms;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FarmListController>();
    final workspace = Get.find<Workspace>();
    final theme = Theme.of(context);

    return ContentConstraint(
      child: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        final error = controller.errorMessage.value;
        if (error != null) {
          return ErrorView(message: error, onRetry: controller.retry);
        }
        final farms = controller.farms.toList();
        if (farms.isEmpty) {
          return EmptyState(
            icon: Icons.agriculture_outlined,
            title: 'dashboard.empty.title'.tr,
            message: 'dashboard.empty.message'.tr,
            actionLabel: 'farm.add'.tr,
            onAction: () => Get.toNamed(Routes.farmNew),
          );
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              '${'dashboard.welcome'.tr}: ${workspace.name}',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.agriculture),
                title: Text(
                  'dashboard.farm_count'
                      .trParams({'count': '${farms.length}'}),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('dashboard.recent'.tr, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final farm in farms.take(3))
              Card(
                child: ListTile(
                  leading: const Icon(Icons.agriculture_outlined),
                  title: Text(farm.name),
                  subtitle:
                      farm.location == null ? null : Text(farm.location!),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Get.toNamed(Routes.farmDetailPath(farm.id)),
                ),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: onOpenFarms,
                child: Text('dashboard.view_all'.tr),
              ),
            ),
          ],
        );
      }),
    );
  }
}
