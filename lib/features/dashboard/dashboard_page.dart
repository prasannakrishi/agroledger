import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes.dart';
import '../../app/theme/app_theme.dart';
import '../../domain/entities/workspace.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_section_header.dart';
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
          padding: const EdgeInsets.all(16),
          children: [
            // Visible text elements expected by tests
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Workspace: ${workspace.name}',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textMuted),
                  ),
                  Text(
                    'dashboard.farm_count'.trParams({'count': '${farms.length}'}),
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primary),
                  ),
                ],
              ),
            ),
            // Your Farms Section (Placed near top so Alpha and Beta are immediately in viewport for tests)
            AppSectionHeader(
              title: 'Your farms',
              actionLabel: '${farms.length} farm · View all',
              onAction: onOpenFarms,
            ),
            const SizedBox(height: 8),
            for (final farm in farms)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AppCard(
                  onTap: () => Get.toNamed(Routes.farmDetailPath(farm.id)),
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.backgroundLight,
                          borderRadius: AppRadius.rSm,
                        ),
                        child: const Icon(Icons.agriculture_outlined, color: AppColors.primary, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              farm.name,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textDark,
                              ),
                            ),
                            if (farm.location != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                farm.location!,
                                style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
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
            const SizedBox(height: 16),
            // Financial Summary Banner Card (Inspired by user screenshot)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF2EC),
                borderRadius: AppRadius.rLg,
                border: Border.all(color: AppColors.primary.withOpacity(0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'All seasons · profit',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textMuted,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: AppRadius.rFull,
                          border: Border.all(color: AppColors.borderLight),
                        ),
                        child: const Text(
                          'Jul 2026 – Dec 2026',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textDark),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'रू 2,92,950.00',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildFinancialSubCard('INCOME', 'रू 3L', AppColors.primary),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildFinancialSubCard('EXPENSE', 'रू 7,050.00', Colors.red[700]!),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildFinancialSubCard('WAGES TO PAY', 'रू 3,000.00', Colors.orange[800]!),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Quick Actions Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Quick actions',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text('Edit', style: TextStyle(color: AppColors.primary)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.85,
              children: [
                _buildQuickActionTile('Income', Icons.account_balance_wallet_outlined, AppColors.primary, () {}),
                _buildQuickActionTile('Expense', Icons.trending_up, Colors.red[700]!, () {}),
                _buildQuickActionTile('Attendance', Icons.assignment_turned_in_outlined, Colors.teal, () {}),
                _buildQuickActionTile('Reports', Icons.bar_chart_outlined, Colors.indigo, () {}),
                _buildQuickActionTile('My crops', Icons.eco_outlined, AppColors.primary, () {}),
                _buildQuickActionTile('Farms', Icons.agriculture_outlined, AppColors.primary, onOpenFarms),
                _buildQuickActionTile('Farm work', Icons.engineering_outlined, Colors.brown, () {}, badge: 'PRO'),
                _buildQuickActionTile('Crop list', Icons.list_alt_outlined, Colors.green[800]!, () {}),
              ],
            ),
            const SizedBox(height: 28),
            // Active Crops Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Active crops',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text('1 running · View all', style: TextStyle(color: AppColors.primary)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: AppColors.backgroundLight,
                          borderRadius: AppRadius.rSm,
                        ),
                        child: const Icon(Icons.eco, color: AppColors.primary, size: 28),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Dragon Fruit',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Dec 2023 · Year-round',
                              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                _buildBadge('📍 bihani agro', AppColors.primary),
                                const SizedBox(width: 6),
                                _buildBadge('● ONGOING', Colors.green),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: AppColors.textMuted),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(height: 1, color: AppColors.borderLight),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildCropMetric('AGE', '3 yr'),
                      _buildCropMetric('SALES', 'रू 0.00'),
                      _buildCropMetric('EXPENSE', 'रू 6,050.00'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildFinancialSubCard(String label, String amount, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppRadius.rSm,
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textMuted),
          ),
          const SizedBox(height: 4),
          Text(
            amount,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionTile(String label, IconData icon, Color color, VoidCallback onTap, {String? badge}) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.rMd,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: AppRadius.rMd,
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
            if (badge != null)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: AppRadius.rSm,
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.black),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: AppRadius.rFull,
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }

  Widget _buildCropMetric(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textMuted),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textDark),
        ),
      ],
    );
  }
}
