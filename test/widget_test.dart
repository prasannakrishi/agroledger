import 'package:agroledger/app/app.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/in_memory_farm_repository.dart';
import 'support/test_binding.dart';

void main() {
  testWidgets('App compiles and instantiates', (WidgetTester tester) async {
    expect(
      AgroLedgerApp(initialBinding: TestBinding(InMemoryFarmRepository())),
      isNotNull,
    );
  });
}
