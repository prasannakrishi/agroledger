import 'package:agroledger/data/repositories/local_entitlement_repository.dart';
import 'package:agroledger/domain/entitlements/entitlement_service.dart';
import 'package:agroledger/domain/entitlements/entitlements.dart';
import 'package:agroledger/domain/entitlements/plan_catalog.dart';
import 'package:agroledger/domain/entitlements/subscription.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeRepository implements EntitlementRepository {
  _FakeRepository(this.snapshot);

  final EntitlementSnapshot snapshot;

  @override
  Future<EntitlementSnapshot> loadSnapshot() async => snapshot;
}

EntitlementService _service([PlanCatalog? catalog]) => EntitlementService(
      catalog: catalog ?? PlanCatalog.builtIn(),
      repository: const LocalEntitlementRepository(),
    );

void main() {
  group('tier ordering', () {
    test('a paid tier includes every lower paid tier', () {
      expect(SubscriptionTier.ultra.includes(SubscriptionTier.max), isTrue);
      expect(SubscriptionTier.max.includes(SubscriptionTier.pro), isTrue);
      expect(SubscriptionTier.pro.includes(SubscriptionTier.basic), isTrue);
      expect(SubscriptionTier.basic.includes(SubscriptionTier.pro), isFalse);
    });
  });

  group('built-in plan catalogue', () {
    final catalog = PlanCatalog.builtIn();

    test('Free has no cloud features', () {
      expect(catalog.featuresFor(SubscriptionTier.free), isEmpty);
    });

    test('Basic unlocks cloud backup/sync and multi-device access', () {
      expect(
        catalog.featuresFor(SubscriptionTier.basic),
        containsAll(<FeatureKey>[
          FeatureKey.cloudBackupSync,
          FeatureKey.multiDeviceAccess,
        ]),
      );
    });

    test('higher paid tiers inherit Basic features', () {
      for (final tier in [
        SubscriptionTier.pro,
        SubscriptionTier.max,
        SubscriptionTier.ultra,
      ]) {
        expect(catalog.featuresFor(tier), contains(FeatureKey.cloudBackupSync));
      }
    });

    test('defines no numeric quota for any tier (none are approved yet)', () {
      for (final tier in SubscriptionTier.values) {
        for (final key in LimitKey.values) {
          expect(catalog.limitFor(tier, key), isNull, reason: '$tier/$key');
        }
      }
    });
  });

  group('resolving a subscription snapshot', () {
    Entitlements resolve(SubscriptionTier tier, SubscriptionStatus status) {
      return _service().resolveSnapshot(
        EntitlementSnapshot(tier: tier, status: status),
      );
    }

    test('the local Free edition grants no paid features', () async {
      final entitlements = await _service().resolve();

      expect(entitlements.effectiveTier, SubscriptionTier.free);
      expect(entitlements.cloudSyncEnabled, isFalse);
    });

    test('active, trial and grace-period Basic subscriptions enable cloud sync', () {
      for (final status in [
        SubscriptionStatus.active,
        SubscriptionStatus.trial,
        SubscriptionStatus.gracePeriod,
      ]) {
        final entitlements = resolve(SubscriptionTier.basic, status);
        expect(entitlements.effectiveTier, SubscriptionTier.basic, reason: '$status');
        expect(entitlements.cloudSyncEnabled, isTrue, reason: '$status');
      }
    });

    test('every other status falls back to Free and keeps the raw status', () {
      for (final status in [
        SubscriptionStatus.none,
        SubscriptionStatus.pending,
        SubscriptionStatus.pastDue,
        SubscriptionStatus.expired,
        SubscriptionStatus.canceled,
        SubscriptionStatus.revoked,
      ]) {
        final entitlements = resolve(SubscriptionTier.basic, status);
        expect(entitlements.effectiveTier, SubscriptionTier.free, reason: '$status');
        expect(entitlements.cloudSyncEnabled, isFalse, reason: '$status');
        expect(entitlements.status, status);
      }
    });

    test('a Pro subscription includes Basic features', () {
      final entitlements =
          resolve(SubscriptionTier.pro, SubscriptionStatus.active);

      expect(entitlements.has(FeatureKey.cloudBackupSync), isTrue);
      expect(entitlements.has(FeatureKey.multiDeviceAccess), isTrue);
    });

    test('a Free snapshot never gains features from its status', () {
      final entitlements = resolve(SubscriptionTier.free, SubscriptionStatus.active);

      expect(entitlements.effectiveTier, SubscriptionTier.free);
      expect(entitlements.cloudSyncEnabled, isFalse);
    });

    test('resolves from the repository', () async {
      final service = EntitlementService(
        catalog: PlanCatalog.builtIn(),
        repository: _FakeRepository(
          const EntitlementSnapshot(
            tier: SubscriptionTier.basic,
            status: SubscriptionStatus.active,
          ),
        ),
      );

      expect((await service.resolve()).cloudSyncEnabled, isTrue);
    });
  });

  group('quotas', () {
    test('no limit means unlimited', () {
      const entitlements = Entitlements.free();

      expect(entitlements.limit(LimitKey.farms), isNull);
      expect(entitlements.canAdd(LimitKey.farms, 0), isTrue);
      expect(entitlements.canAdd(LimitKey.farms, 100000), isTrue);
    });

    test('server-provided limits block only NEW records at the limit', () {
      final entitlements = _service().resolveSnapshot(
        const EntitlementSnapshot(
          tier: SubscriptionTier.basic,
          status: SubscriptionStatus.active,
          limits: {LimitKey.farms: 3},
        ),
      );

      expect(entitlements.limit(LimitKey.farms), 3);
      expect(entitlements.canAdd(LimitKey.farms, 2), isTrue);
      expect(entitlements.canAdd(LimitKey.farms, 3), isFalse);
      // Already above the limit (e.g. after a downgrade): adding is blocked,
      // existing records are not affected by this check.
      expect(entitlements.canAdd(LimitKey.farms, 7), isFalse);
    });

    test('catalogue limits apply when the server sends none', () {
      final catalog = PlanCatalog(const <PlanDefinition>[
        PlanDefinition(tier: SubscriptionTier.free),
        PlanDefinition(
          tier: SubscriptionTier.basic,
          limits: {LimitKey.activeWorkers: 5},
        ),
      ]);
      final entitlements = _service(catalog).resolveSnapshot(
        const EntitlementSnapshot(
          tier: SubscriptionTier.basic,
          status: SubscriptionStatus.active,
        ),
      );

      expect(entitlements.limit(LimitKey.activeWorkers), 5);
    });

    test('a lapsed subscription drops paid-plan limit overrides', () {
      final entitlements = _service().resolveSnapshot(
        const EntitlementSnapshot(
          tier: SubscriptionTier.basic,
          status: SubscriptionStatus.expired,
          limits: {LimitKey.farms: 3},
        ),
      );

      expect(entitlements.limit(LimitKey.farms), isNull);
    });
  });

  group('local data is never gated', () {
    test('no feature key exists for core local farm management', () {
      final ids = FeatureKey.values.map((f) => f.id).toList();

      expect(ids.every((id) => id.startsWith('cloud.')), isTrue);
    });
  });
}
