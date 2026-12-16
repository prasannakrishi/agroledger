import '../../domain/entitlements/entitlement_service.dart';
import '../../domain/entitlements/subscription.dart';

/// Entitlement source for the local Free edition: there is no account and no
/// server, so the snapshot is always Free. It performs no I/O.
///
/// A later cloud stage adds a repository that returns a server-confirmed
/// snapshot (with a bounded offline cache) behind the same interface.
class LocalEntitlementRepository implements EntitlementRepository {
  const LocalEntitlementRepository();

  @override
  Future<EntitlementSnapshot> loadSnapshot() async =>
      const EntitlementSnapshot.free();
}
