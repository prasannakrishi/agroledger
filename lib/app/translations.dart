import 'package:get/get.dart';

/// Localization-ready string table (GetX translations).
///
/// Stage 1 ships English only. To add Nepali, add an `ne_NP` entry with the
/// same keys; every user-visible string in the UI goes through `'key'.tr`.
class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => const {'en_US': _en};
}

const Map<String, String> _en = {
  'app.name': 'AgroLedger',
  'app.tagline': 'Every Farm. Every Record. One Platform.',
  'nav.dashboard': 'Dashboard',
  'nav.farms': 'Farms',
  'nav.about': 'About',
  'common.retry': 'Retry',
  'common.cancel': 'Cancel',
  'common.delete': 'Delete',
  'common.edit': 'Edit',
  'common.save': 'Save',
  'splash.loading': 'Preparing your local workspace...',
  'splash.error.title': 'AgroLedger could not start',
  'dashboard.welcome': 'Workspace',
  'dashboard.farm_count': 'Farms registered: @count',
  'dashboard.recent': 'Your farms',
  'dashboard.view_all': 'View all farms',
  'dashboard.empty.title': 'No farms yet',
  'dashboard.empty.message':
      'Add your first farm to start keeping records. Everything is saved on this device and works without internet.',
  'farm.add': 'Add farm',
  'farm.new_title': 'New farm',
  'farm.edit': 'Edit farm',
  'farm.detail.title': 'Farm',
  'farm.field.name': 'Farm name',
  'farm.field.location': 'Location (optional)',
  'farm.field.description': 'Description (optional)',
  'farm.created': 'Created',
  'farm.updated': 'Last updated',
  'farm.land_plots.title': 'Land and plots',
  'farm.land_plots.message':
      'Land and plot management will be available in a later version.',
  'farm.empty.title': 'No farms yet',
  'farm.empty.message':
      'Tap "Add farm" to create your first farm. Your data stays on this device.',
  'farm.not_found': 'This farm could not be found.',
  'farm.delete.title': 'Delete farm?',
  'farm.delete.message':
      'Delete "@name"? The farm and any land and plots in it will be removed from the app.',
  'about.workspace': 'Workspace',
  'about.storage': 'Data storage',
  'about.storage_value': 'On this device (works offline)',
  'about.schema': 'Database schema version',
  'about.environment': 'Environment',
  'about.plan': 'Plan',
  'about.cloud': 'Cloud backup and sync',
  'about.cloud_free': 'Not included in the Free edition',
  'about.cloud_pending': 'Included in your plan (not yet available in this build)',
  'tier.free': 'Free',
  'tier.basic': 'Basic',
  'tier.pro': 'Pro',
  'tier.max': 'Max',
  'tier.ultra': 'Ultra',
};
