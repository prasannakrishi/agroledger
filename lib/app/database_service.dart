import 'dart:async';

import 'package:get/get.dart';

import '../database/app_database.dart';

/// Owns the [AppDatabase] for the lifetime of the app and closes it when the
/// service is disposed.
///
/// SQLite commits are durable as soon as a transaction completes, so data is
/// safe even if the OS kills the app without calling `onClose`.
class DatabaseService extends GetxService {
  DatabaseService(this.database);

  final AppDatabase database;

  @override
  void onClose() {
    unawaited(database.close());
    super.onClose();
  }
}
