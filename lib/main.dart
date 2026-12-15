import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'app/app_binding.dart';
import 'app/routes.dart';
import 'config/app_config.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Surface unexpected asynchronous errors in the log instead of failing silently.
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    debugPrint('Unhandled error: $error\n$stack');
    return true;
  };

  runApp(
    AgroLedgerApp(
      initialBinding: AppBinding(AppConfig.fromEnvironment()),
      initialRoute: Routes.splash,
    ),
  );
}
