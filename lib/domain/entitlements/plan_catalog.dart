import 'subscription.dart';

/// A capability that a subscription can unlock.
///
/// Core local farm management is intentionally NOT a feature key: it is never
/// gated, so it can never be disabled by a plan, an expiry or a downgrade.
/// Add a value here only when the capability is approved and implemented.
enum FeatureKey {
  /// Authenticated cloud backup and synchronization (Basic and above).
  cloudBackupSync('cloud.backup_sync'),

  /// Authorized multi-device access (Basic and above).
  multiDeviceAccess('cloud.multi_device');

  const FeatureKey(this.id);

  /// Stable identifier shared with the backend plan/feature tables.
  final String id;
}

/// What one tier adds on top of the tier below it.
class PlanDefinition {
  const PlanDefinition({
    required this.tier,
    this.features = const <FeatureKey>{},
    this.limits = const <LimitKey, int>{},
  });

  final SubscriptionTier tier;

  /// Features introduced by this tier (inherited by every higher tier).
  final Set<FeatureKey> features;

  /// Quotas for this tier. A missing key means no limit.
  final Map<LimitKey, int> limits;
}

/// The plan catalogue: which features and quotas belong to which tier.
///
/// The authoritative catalogue will live in backend data. [PlanCatalog.builtIn]
/// is the offline default and contains only facts that are approved today.
class PlanCatalog {
  PlanCatalog(Iterable<PlanDefinition> plans)
      : _plans = {for (final plan in plans) plan.tier: plan};

  /// Approved facts only: Basic unlocks cloud backup/sync and multi-device
  /// access. No prices and no numeric quotas are defined (not yet approved).
  /// Pro, Max and Ultra add their features here when they are built.
  factory PlanCatalog.builtIn() {
    return PlanCatalog(const <PlanDefinition>[
      PlanDefinition(tier: SubscriptionTier.free),
      PlanDefinition(
        tier: SubscriptionTier.basic,
        features: <FeatureKey>{
          FeatureKey.cloudBackupSync,
          FeatureKey.multiDeviceAccess,
        },
      ),
      PlanDefinition(tier: SubscriptionTier.pro),
      PlanDefinition(tier: SubscriptionTier.max),
      PlanDefinition(tier: SubscriptionTier.ultra),
    ]);
  }

  final Map<SubscriptionTier, PlanDefinition> _plans;

  /// Features of [tier]: its own plus those of every lower paid tier.
  /// Free never inherits and is never inherited.
  Set<FeatureKey> featuresFor(SubscriptionTier tier) {
    if (tier == SubscriptionTier.free) {
      return Set<FeatureKey>.of(_plans[tier]?.features ?? const <FeatureKey>{});
    }
    final result = <FeatureKey>{};
    for (final candidate in SubscriptionTier.values) {
      if (candidate == SubscriptionTier.free) {
        continue;
      }
      if (tier.includes(candidate)) {
        result.addAll(_plans[candidate]?.features ?? const <FeatureKey>{});
      }
    }
    return result;
  }

  /// Quota for [key] under [tier] (null = unlimited). Limits are NOT inherited:
  /// each tier states its own.
  int? limitFor(SubscriptionTier tier, LimitKey key) => _plans[tier]?.limits[key];
}
