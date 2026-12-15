import 'dart:math';

/// Produces a new stable record identifier.
typedef IdGenerator = String Function();

/// Returns the current instant. Injected so tests can control time.
typedef Clock = DateTime Function();

final Random _secureRandom = Random.secure();

/// Generates a random (version 4) UUID.
///
/// Client-generated UUIDs are the primary keys of every business record so the
/// same ID can later be used unchanged in the cloud (docs/DATA_MODEL.md).
String generateUuidV4() {
  final bytes = List<int>.generate(16, (_) => _secureRandom.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40; // version 4
  bytes[8] = (bytes[8] & 0x3f) | 0x80; // RFC 4122 variant
  final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}

/// Default [Clock].
DateTime systemClock() => DateTime.now();
