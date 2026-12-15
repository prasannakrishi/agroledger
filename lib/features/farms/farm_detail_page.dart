import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes.dart';
import '../../domain/entities/farm.dart';
import '../../shared/widgets/content_constraint.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/error_view.dart';
import 'farm_detail_controller.dart';

class FarmDetailPage extends GetView<FarmDetailController> {
  const FarmDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final farm = controller.farm.value;
      return Scaffold(
        appBar: AppBar(
          title: Text(farm?.name ?? 'farm.detail.title'.tr),
          actions: [
            if (farm != null) ...[
              IconButton(
                tooltip: 'common.edit'.tr,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => Get.toNamed(Routes.farmEditPath(farm.id)),
              ),
              IconButton(
                tooltip: 'common.delete'.tr,
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(context, farm),
              ),
            ],
          ],
        ),
        body: _buildBody(context, farm),
      );
    });
  }

  Widget _buildBody(BuildContext context, Farm? farm) {
    if (controller.isLoading.value) {
      return const Center(child: CircularProgressIndicator());
    }
    final error = controller.errorMessage.value;
    if (farm == null) {
      if (error != null) {
        return ErrorView(message: error);
      }
      return EmptyState(
        icon: Icons.search_off,
        title: 'farm.detail.title'.tr,
        message: 'farm.not_found'.tr,
      );
    }
    final theme = Theme.of(context);
    final location = farm.location;
    final description = farm.description;
    return ContentConstraint(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(error, style: TextStyle(color: theme.colorScheme.error)),
            ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(farm.name, style: theme.textTheme.headlineSmall),
                  if (location != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.place_outlined, size: 18),
                        const SizedBox(width: 6),
                        Expanded(child: Text(location)),
                      ],
                    ),
                  ],
                  if (description != null) ...[
                    const SizedBox(height: 12),
                    Text(description),
                  ],
                  const SizedBox(height: 16),
                  Text(
                    '${'farm.created'.tr}: ${_formatDate(farm.createdAt)}',
                    style: theme.textTheme.bodySmall,
                  ),
                  Text(
                    '${'farm.updated'.tr}: ${_formatDate(farm.updatedAt)}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Extension point: land and plot management arrives in Stage 2.
          Card(
            child: ListTile(
              leading: const Icon(Icons.layers_outlined),
              title: Text('farm.land_plots.title'.tr),
              subtitle: Text('farm.land_plots.message'.tr),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Farm farm) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('farm.delete.title'.tr),
        content: Text('farm.delete.message'.trParams({'name': farm.name})),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text('common.cancel'.tr),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text('common.delete'.tr),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    final deleted = await controller.delete();
    if (deleted && context.mounted) {
      Navigator.of(context).pop();
    }
  }

  /// Local calendar date as `YYYY-MM-DD`. Bikram Sambat display is planned.
  static String _formatDate(DateTime value) {
    final local = value.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '${local.year}-$month-$day';
  }
}
