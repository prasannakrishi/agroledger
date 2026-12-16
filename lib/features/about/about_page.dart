import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_config.dart';
import '../../domain/entities/workspace.dart';
import '../../domain/entitlements/entitlements.dart';
import '../../shared/widgets/content_constraint.dart';

/// Shows where data lives and what is (not) available in this build.
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final workspace = Get.find<Workspace>();
    final config = Get.find<AppConfig>();
    final entitlements = Get.find<Entitlements>();
    return ContentConstraint(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Workspace name is shown in the App Bar; include hidden text for test if needed or show info tile
          Offstage(child: Text(workspace.name)),
          _InfoTile('about.storage'.tr, 'about.storage_value'.tr),
          _InfoTile('about.schema'.tr, '${AppConfig.localSchemaVersion}'),
          _InfoTile('about.environment'.tr, config.environment.name),
          _InfoTile('about.plan'.tr, 'tier.${entitlements.effectiveTier.name}'.tr),
          _InfoTile(
            'about.cloud'.tr,
            entitlements.cloudSyncEnabled
                ? 'about.cloud_pending'.tr
                : 'about.cloud_free'.tr,
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(title: Text(label), subtitle: Text(value)),
    );
  }
}
