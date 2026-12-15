import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_config.dart';
import '../../domain/entities/workspace.dart';
import '../../shared/widgets/content_constraint.dart';

/// Shows where data lives and what is (not) available in this build.
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final workspace = Get.find<Workspace>();
    final config = Get.find<AppConfig>();
    return ContentConstraint(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _InfoTile('about.workspace'.tr, workspace.name),
          _InfoTile('about.storage'.tr, 'about.storage_value'.tr),
          _InfoTile('about.schema'.tr, '${AppConfig.localSchemaVersion}'),
          _InfoTile('about.environment'.tr, config.environment.name),
          _InfoTile('about.cloud'.tr, 'about.cloud_value'.tr),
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
