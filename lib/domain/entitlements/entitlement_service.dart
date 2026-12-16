import 'entitlements.dart';
import 'plan_catalog.dart';
import 'subscription.dart';

/// Source of the latest authoritative entitlement snapshot.
abstract class EntitlementRepository {
  Future<EntitlementSnapshot> loadSnapshot();
}

/// Turns an [EntitlementSnapshot] into [Entitlements] using the [PlanCatalog].
class EntitlementService {
  EntitlementService({
    required PlanCatalog catalog,
    required EntitlementRepository repository,
  })  : _catalog = catalog,
        _repository = repository;

  final PlanCatalog _catalog;
  final EntitlementRepository _repository;

  Future<Entitlements> resolve() async {
    return resolveSnapshot(await _repository.loadSnapshot());
  }

  Entitlements resolveSnapshot(EntitlementSnapshot snapshot) {
    final tier = _effectiveTier(snapshot);
    if (tier == SubscriptionTier.free) {
      return Entitlements(
        effectiveTier: tier,
        status: snapshot.status,
        features: _catalog.featuresFor(tier),
        limits: <LimitKey, int>{
          for (final key in LimitKey.values)
            if (_catalog.limitFor(tier, key) != null)
              key: _catalog.limitFor(tier, key)!,
        },
      );
    }
    return Entitlements(
      effectiveTier: tier,
      status: snapshot.status,
      features: _catalog.featuresFor(tier),
      limits: <LimitKey, int>{
        for (final key in LimitKey.values)
          if ((snapshot.limits[key] ?? _catalog.limitFor(tier, key)) != null)
            key: (snapshot.limits[key] ?? _catalog.limitFor(tier, key))!,
      },
    );
  }

  /// Paid features apply only while the authoritative status says the
  /// subscription is in good standing (active, trial or grace period). Every
  /// other state falls back to Free: paid access is never assumed without
  /// confirmation. Local data stays fully accessible in all cases.
  ///
  /// Device time is deliberately not consulted.
  SubscriptionTier _effectiveTier(EntitlementSnapshot snapshot) {
    if (snapshot.tier == SubscriptionTier.free) {
      return SubscriptionTier.free;
    }
    switch (snapshot.status) {
      case SubscriptionStatus.active:
      case SubscriptionStatus.trial:
      case SubscriptionStatus.gracePeriod:
        return snapshot.tier;
      case SubscriptionStatus.none:
      case SubscriptionStatus.pending:
      case SubscriptionStatus.pastDue:
      case SubscriptionStatus.expired:
      case SubscriptionStatus.canceled:
      case SubscriptionStatus.revoked:
        return SubscriptionTier.free;
    }
  }
}
