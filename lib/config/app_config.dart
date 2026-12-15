import '../database/app_database.dart';

/// Deployment environment. Selected at build time with
/// `--dart-define=AGROLEDGER_ENV=prod` (defaults to `dev`).
enum AppEnvironment { dev, prod }

/// Static application configuration.
///
/// Stage 1 contains no cloud configuration on purpose: the Free/local path must
/// never depend on Supabase (see docs/ARCHITECTURE.md). Supabase URL/key
/// configuration is introduced in a later stage behind a data-source interface.
class AppConfig {
  const AppConfig({required this.environment});

  factory AppConfig.fromEnvironment() {
    return AppConfig(
      environment: _environmentName == 'prod'
          ? AppEnvironment.prod
          : AppEnvironment.dev,
    );
  }

  static const String _environmentName = String.fromEnvironment(
    'AGROLEDGER_ENV',
    defaultValue: 'dev',
  );

  /// Local schema version shipped with this build (for diagnostics).
  static const int localSchemaVersion = AppDatabase.currentSchemaVersion;

  final AppEnvironment environment;

  /// Database file base name, e.g. `agroledger_dev` -> `agroledger_dev.sqlite`.
  String get databaseName => 'agroledger_${environment.name}';

  /// Cloud backup/sync is not implemented in Stage 1.
  bool get cloudSyncAvailable => false;
}
