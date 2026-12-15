import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'routes.dart';
import 'theme/app_theme.dart';
import 'translations.dart';

class AgroLedgerApp extends StatelessWidget {
  const AgroLedgerApp({
    super.key,
    required this.initialBinding,
    this.initialRoute = Routes.splash,
  });

  /// Registers the app-wide dependencies. Production uses `AppBinding`; tests
  /// pass a binding with fakes.
  final Bindings initialBinding;
  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'AgroLedger',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      translations: AppTranslations(),
      locale: const Locale('en', 'US'),
      fallbackLocale: const Locale('en', 'US'),
      initialBinding: initialBinding,
      initialRoute: initialRoute,
      getPages: AppPages.pages,
    );
  }
}
