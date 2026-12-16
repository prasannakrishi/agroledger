import 'package:agroledger/app/app.dart';
import 'package:agroledger/app/routes.dart';
import 'package:agroledger/domain/entities/farm.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import '../support/in_memory_farm_repository.dart';
import '../support/test_binding.dart';

void main() {
  late InMemoryFarmRepository repository;

  setUp(() {
    Get.reset();
    repository = InMemoryFarmRepository();
  });

  tearDown(() {
    Get.reset();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      AgroLedgerApp(
        initialBinding: TestBinding(repository),
        initialRoute: Routes.home,
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder bottomNav(String label) => find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      );

  Future<void> openFarmsTab(WidgetTester tester) async {
    await tester.tap(bottomNav('Farms'));
    await tester.pumpAndSettle();
  }

  Future<void> fillAndSave(
    WidgetTester tester, {
    required String name,
    String? location,
  }) async {
    await tester.enterText(find.widgetWithText(TextField, 'Farm name'), name);
    if (location != null) {
      await tester.enterText(
        find.widgetWithText(TextField, 'Location (optional)'),
        location,
      );
    }
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
  }

  group('empty states', () {
    testWidgets('dashboard explains how to add the first farm', (tester) async {
      await pumpApp(tester);

      expect(find.text('No farms yet'), findsOneWidget);
      // The empty-state action is FilledButton.icon (a private subclass), which
      // `find.byType(FilledButton)` does not match, so look it up by its label.
      expect(find.text('Add farm'), findsOneWidget);
    });

    testWidgets('farm list shows an empty state', (tester) async {
      await pumpApp(tester);
      await openFarmsTab(tester);

      expect(find.text('No farms yet'), findsOneWidget);
    });
  });

  group('farm CRUD flow', () {
    testWidgets('creates a farm and shows it in the list', (tester) async {
      await pumpApp(tester);
      await openFarmsTab(tester);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(find.text('New farm'), findsOneWidget);

      await fillAndSave(tester, name: 'Green Valley', location: 'Chitwan');

      expect(find.text('Green Valley'), findsOneWidget);
      expect(find.text('Chitwan'), findsOneWidget);
      expect((await repository.getFarms()).single.name, 'Green Valley');
    });

    testWidgets('shows a validation message for an empty name', (tester) async {
      await pumpApp(tester);
      await openFarmsTab(tester);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      expect(find.text('Farm name is required.'), findsOneWidget);
      expect(find.text('New farm'), findsOneWidget);
      expect(await repository.getFarms(), isEmpty);
    });

    testWidgets('shows a message for a duplicate farm name', (tester) async {
      await repository.createFarm(const FarmDraft(name: 'Green Valley'));
      await pumpApp(tester);
      await openFarmsTab(tester);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      await fillAndSave(tester, name: 'green valley');

      expect(find.text('A farm with this name already exists.'), findsOneWidget);
      expect(await repository.getFarms(), hasLength(1));
    });

    testWidgets('opens farm details from the list', (tester) async {
      await repository.createFarm(
        const FarmDraft(
          name: 'Green Valley',
          location: 'Chitwan',
          description: 'Rice and vegetables',
        ),
      );
      await pumpApp(tester);
      await openFarmsTab(tester);

      await tester.tap(find.text('Green Valley'));
      await tester.pumpAndSettle();

      expect(find.text('Green Valley'), findsWidgets);
      expect(find.text('Chitwan'), findsOneWidget);
      expect(find.text('Rice and vegetables'), findsOneWidget);
      expect(find.text('Land and plots'), findsOneWidget);
    });

    testWidgets('edits a farm', (tester) async {
      final farm = await repository.createFarm(
        const FarmDraft(name: 'Green Valley', location: 'Chitwan'),
      );
      await pumpApp(tester);
      await openFarmsTab(tester);
      await tester.tap(find.text('Green Valley'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Edit'));
      await tester.pumpAndSettle();

      final nameField = tester.widget<TextField>(
        find.widgetWithText(TextField, 'Farm name'),
      );
      expect(nameField.controller!.text, 'Green Valley');

      await fillAndSave(tester, name: 'Green Valley Farm');

      expect(find.text('Green Valley Farm'), findsWidgets);
      expect((await repository.getFarm(farm.id))!.name, 'Green Valley Farm');
    });

    testWidgets('deletes a farm only after confirmation', (tester) async {
      await repository.createFarm(const FarmDraft(name: 'Green Valley'));
      await pumpApp(tester);
      await openFarmsTab(tester);
      await tester.tap(find.text('Green Valley'));
      await tester.pumpAndSettle();

      // Cancel keeps the farm.
      await tester.tap(find.byTooltip('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Delete farm?'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
      await tester.pumpAndSettle();
      expect(await repository.getFarms(), hasLength(1));

      // Confirm removes it and returns to the (now empty) list.
      await tester.tap(find.byTooltip('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(await repository.getFarms(), isEmpty);
      expect(find.text('No farms yet'), findsOneWidget);
    });
  });

  group('dashboard', () {
    testWidgets('summarises existing farms', (tester) async {
      await repository.createFarm(const FarmDraft(name: 'Alpha'));
      await repository.createFarm(const FarmDraft(name: 'Beta'));
      await pumpApp(tester);

      expect(find.text('Farms registered: 2'), findsOneWidget);
      expect(find.text('Alpha'), findsOneWidget);
      expect(find.text('Beta'), findsOneWidget);
      expect(find.text('Workspace: Test Workspace'), findsOneWidget);
    });
  });

  group('navigation and layout', () {
    testWidgets('narrow screens use a bottom navigation bar', (tester) async {
      await pumpApp(tester);

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
    });

    testWidgets('wide screens use a navigation rail', (tester) async {
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await pumpApp(tester);

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    });

    testWidgets('the add button is offered on the farms tab only', (tester) async {
      await pumpApp(tester);
      expect(find.byType(FloatingActionButton), findsNothing);

      await openFarmsTab(tester);
      expect(find.byType(FloatingActionButton), findsOneWidget);
    });

    testWidgets('about page states that data is local and shows the Free plan', (tester) async {
      await pumpApp(tester);

      await tester.tap(bottomNav('About'));
      await tester.pumpAndSettle();

      expect(find.text('On this device (works offline)'), findsOneWidget);
      expect(find.text('Free'), findsOneWidget);
      expect(find.text('Not included in the Free edition'), findsOneWidget);
      expect(find.text('Test Workspace'), findsOneWidget);
    });
  });
}
