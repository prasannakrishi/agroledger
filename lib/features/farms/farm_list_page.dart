import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes.dart';
import '../../shared/widgets/content_constraint.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/error_view.dart';
import 'farm_list_controller.dart';

class FarmListPage extends StatelessWidget {
  const FarmListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FarmListController>();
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
            title: 'farm.empty.title'.tr,
            message: 'farm.empty.message'.tr,
            actionLabel: 'farm.add'.tr,
            onAction: () => Get.toNamed(Routes.farmNew),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          itemCount: farms.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final farm = farms[index];
            final location = farm.location;
            return Card(
              child: ListTile(
                leading: const Icon(Icons.agriculture),
                title: Text(farm.name),
                subtitle: location == null ? null : Text(location),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Get.toNamed(Routes.farmDetailPath(farm.id)),
              ),
            );
          },
        );
      }),
    );
  }
}
