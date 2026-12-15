import 'package:agroledger/core/utils/id_generator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('generateUuidV4 returns a well-formed version 4 UUID', () {
    final id = generateUuidV4();
    expect(
      id,
      matches(RegExp(
        r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
      )),
    );
  });

  test('generateUuidV4 does not repeat across many calls', () {
    final ids = List<String>.generate(1000, (_) => generateUuidV4());
    expect(ids.toSet().length, ids.length);
  });
}
