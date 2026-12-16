/// Commercial tiers (docs/SUBSCRIPTION_PLANS.md). Free is the local-only entry
/// edition; each paid tier includes the capabilities of the paid tiers below it.
enum SubscriptionTier {
  free,
  basic,
  pro,
  max,
  ultra;

  /// Paid tiers are ordered: a higher tier includes every lower paid tier.
  bool includes(SubscriptionTier other) => index >= other.index;
}

/// Lifecycle state reported by the (future) trusted backend.
enum SubscriptionStatus {
  /// No subscription exists (Free edition, or never subscribed).
  none,
  pending,
  trial,
  active,
  gracePeriod,
  pastDue,
  expired,
  canceled,
  revoked,
}

/// The entitlement facts for the current workspace, as last reported by the
/// authoritative source.
///
/// Today the only source is the local Free edition. A later cloud stage adds a
/// repository that returns a server-confirmed (and cached) snapshot. The
/// snapshot deliberately carries no expiry timestamps: device time must not
/// decide subscription validity (docs/OFFLINE_AND_SYNC.md section 5).
class EntitlementSnapshot {
  const EntitlementSnapshot({
    required this.tier,
    required this.status,
    this.limits = const <LimitKey, int>{},
    this.refreshedAt,
  });

  /// The local Free edition: no account, no subscription.
  const EntitlementSnapshot.free()
      : tier = SubscriptionTier.free,
        status = SubscriptionStatus.none,
        limits = const <LimitKey, int>{},
        refreshedAt = null;

  final SubscriptionTier tier;
  final SubscriptionStatus status;

  /// Server-provided per-organization quotas. A missing key means "no limit
  /// from this source"; the plan catalogue may still define one.
  final Map<LimitKey, int> limits;

  /// When the authoritative source last confirmed this snapshot (informational).
  final DateTime? refreshedAt;
}

/// Quota dimensions named in docs/SUBSCRIPTION_PLANS.md section 4. No numeric
/// value is approved yet, so none is defined anywhere in code.
enum LimitKey {
  farms,
  plots,
  activeCropSeasons,
  activeWorkers,
  members,
}
