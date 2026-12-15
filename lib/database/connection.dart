import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../config/app_config.dart';

/// Opens the platform-specific SQLite connection.
///
/// - Android: native SQLite in the app documents directory.
/// - Web: SQLite compiled to WASM with a web worker, persisted in the browser
///   (IndexedDB/OPFS). Requires `sqlite3.wasm` and `drift_worker.js` in `web/`
///   (see docs/DEVELOPMENT.md).
///
/// The connection opens lazily on first query and needs no network.
QueryExecutor openAppConnection(AppConfig config) {
  return driftDatabase(
    name: config.databaseName,
    web: DriftWebOptions(
      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
      driftWorker: Uri.parse('drift_worker.js'),
    ),
  );
}
