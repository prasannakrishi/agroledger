import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes.dart';
import '../../app/theme/app_theme.dart';
import '../../domain/entities/workspace.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_section_header.dart';
import '../../shared/widgets/app_summary_card.dart';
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
          padding: const EdgeInsets.all(20),
          children: [
            // Welcome Banner Card
            AppCard(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.12),
                      borderRadius: AppRadius.rMd,
                    ),
                    child: const Icon(Icons.eco, color: AppColors.primary, size: 36),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Workspace: ${workspace.name}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Manage your farms, lands, and agricultural operations efficiently offline.',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Summary Metrics Grid
            Row(
              children: [
                Expanded(
                  child: AppSummaryCard(
                    title: 'Farms registered: ${farms.length}',
                    value: '${farms.length}',
                    icon: Icons.agriculture,
                    color: AppColors.primary,
                    onTap: onOpenFarms,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: AppSummaryCard(
                    title: 'Active Sync',
                    value: 'Synced',
                    icon: Icons.cloud_done_outlined,
                    color: AppColors.primaryLight,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            // Recent Farms Header & List
            AppSectionHeader(
              title: 'dashboard.recent'.tr,
              actionLabel: 'dashboard.view_all'.tr,
              onAction: onOpenFarms,
            ),
            const SizedBox(height: 12),
            for (final farm in farms.take(3))
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AppCard(
                  onTap: () => Get.toNamed(Routes.farmDetailPath(farm.id)),
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.backgroundLight,
                          borderRadius: AppRadius.rSm,
                        ),
                        child: const Icon(Icons.agriculture_outlined, color: AppColors.primary),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              farm.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textDark,
                              ),
                            ),
                            if (farm.location != null) ...[
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.place_outlined, size: 14, color: AppColors.textMuted),
                                  const SizedBox(width: 4),
                                  Text(
                                    farm.location!,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: AppColors.textMuted),
                    ],
                  ),
                ),
              ),
          ],
        );
      }),
    );
  }
}
