import 'plan_catalog.dart';
import 'subscription.dart';

/// What the current workspace is allowed to do, resolved from a snapshot.
///
/// This is the single place the app asks "is feature X available?" and "may
/// another record be added?". Widgets must call these methods and must not
/// compare tiers or hardcode restrictions themselves.
///
/// Entitlements only gate paid capabilities and the creation of NEW records
/// beyond a configured quota. They never hide, lock or delete existing local
/// data.
class Entitlements {
  const Entitlements({
    required this.effectiveTier,
    required this.status,
    required Set<FeatureKey> features,
    required Map<LimitKey, int> limits,
  })  : _features = features,
        _limits = limits;

  /// The local Free edition (no subscription).
  const Entitlements.free()
      : effectiveTier = SubscriptionTier.free,
        status = SubscriptionStatus.none,
        _features = const <FeatureKey>{},
        _limits = const <LimitKey, int>{};

  /// The tier whose features currently apply (Free when a subscription is not
  /// in a state that grants paid access).
  final SubscriptionTier effectiveTier;

  /// The raw subscription status behind [effectiveTier], for display.
  final SubscriptionStatus status;

  final Set<FeatureKey> _features;
  final Map<LimitKey, int> _limits;

  bool has(FeatureKey feature) => _features.contains(feature);

  /// Quota for [key], or null when unlimited.
  int? limit(LimitKey key) => _limits[key];

  /// True when one more record may be created given [currentCount] existing
  /// active records. Existing records are never affected.
  bool canAdd(LimitKey key, int currentCount) {
    final max = limit(key);
    return max == null || currentCount < max;
  }

  bool get cloudSyncEnabled => has(FeatureKey.cloudBackupSync);
}
