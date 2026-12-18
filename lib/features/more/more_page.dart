import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';

/// Navigation-only More hub prototype. Feature actions are intentionally deferred.
class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(title: const Text('More')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _profileCard(context),
          const SizedBox(height: 16),
          _section('DATA & SYNC', [
            _item(context, Icons.cloud_upload_outlined, 'Cloud Sync', 'Paid cloud backup and synchronization'),
            _item(context, Icons.backup_outlined, 'Backup & Restore', 'Local backup for everyone; cloud backup on paid plans'),
          ]),
          _section('PREFERENCES', [
            _item(context, Icons.notifications_outlined, 'Notifications', 'Notification preferences and reminder management'),
            _item(context, Icons.language, 'Language & Region', 'Language, currency, date and number formats'),
            _item(context, Icons.palette_outlined, 'Appearance', 'Light, dark and system theme'),
          ]),
          _section('DATA MANAGEMENT', [
            _item(context, Icons.file_download_outlined, 'Export Data', 'Export available farm records'),
            _item(context, Icons.storage_outlined, 'Storage Management', 'Local database and storage usage'),
            _item(context, Icons.delete_sweep_outlined, 'Recycle Bin', 'Restore or permanently delete removed records'),
          ]),
          _section('DEVICES & INTEGRATIONS', [
            _item(context, Icons.devices_outlined, 'Connected Devices', 'View and manage supported devices'),
            _item(context, Icons.face_retouching_natural, 'Biometric Devices', 'Face-scan attendance on eligible plans'),
            _item(context, Icons.draw_outlined, 'Signature Pad', 'USB OTG payment-received verification on eligible plans'),
            _item(context, Icons.bluetooth, 'Hardware Connections', 'Supported Bluetooth and USB connections'),
          ]),
          _section('SECURITY & ACCESS', [
            _item(context, Icons.lock_outline, 'App Lock', 'Available on paid subscriptions'),
            _item(context, Icons.privacy_tip_outlined, 'Privacy & Permissions', 'Review app permissions and privacy information'),
            _item(context, Icons.phone_android, 'Device Information', 'App version and device details'),
          ]),
          _section('HELP & INFORMATION', [
            _item(context, Icons.menu_book_outlined, 'User Guide', 'Learn how to use AgroLedger'),
            _item(context, Icons.help_outline, 'Frequently Asked Questions', 'Answers to common questions'),
            _item(context, Icons.support_agent, 'Contact Support', 'Contact the AgroLedger support team'),
            _item(context, Icons.bug_report_outlined, 'Report a Problem', 'Send a problem report or suggestion'),
            _item(context, Icons.info_outline, 'About AgroLedger', 'Application and company information'),
            _item(context, Icons.policy_outlined, 'Privacy Policy & Terms', 'Privacy, data protection and terms'),
          ]),
          const SizedBox(height: 12),
          const Center(child: Text('AgroLedger', style: TextStyle(color: AppColors.textMuted, fontSize: 12))),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _profileCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundColor: AppColors.primary.withOpacity(0.10),
                  child: const Icon(Icons.agriculture, color: AppColors.primary, size: 26),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Farm workspace', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textDark)),
                      SizedBox(height: 3),
                      Text('Farm and owner profile', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.textMuted),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(),
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('AgroLedger plan', style: TextStyle(fontWeight: FontWeight.w700)),
                      SizedBox(height: 3),
                      Text('Current subscription', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                    ],
                  ),
                ),
                TextButton(onPressed: () => _showPrototypeNotice(context), child: const Text('Explore plans')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 9),
            child: Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.0, color: AppColors.textMuted)),
          ),
          Card(
            child: Column(
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  children[i],
                  if (i < children.length - 1) const Divider(height: 1, indent: 56),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _item(BuildContext context, IconData icon, String title, String subtitle) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted),
      onTap: () => _showPrototypeNotice(context),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
    );
  }

  static void _showPrototypeNotice(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('UI prototype only. This feature will be implemented later.')),
    );
  }
}
