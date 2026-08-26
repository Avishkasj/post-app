/// Compile-time application configuration.
///
/// Values are read via `String.fromEnvironment` / `int.fromEnvironment`,
/// which means they are baked in at *build/run* time via `--dart-define`
/// flags (see README.md for the exact commands for each environment) and
/// are NOT re-readable/writable at runtime. This is intentional: it keeps
/// environment configuration out of source control, out of runtime state,
/// and impossible to accidentally mutate from application code.
///
/// If no `--dart-define` values are supplied, the defaults below match the
/// "Development" environment so that a plain `flutter run` still works.
class AppConfig {
  const AppConfig._();

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://dummyjson.com',
  );

  static const int paginationLimit = int.fromEnvironment(
    'PAGINATION_LIMIT',
    defaultValue: 10,
  );

  static const int searchDebounceMs = int.fromEnvironment(
    'SEARCH_DEBOUNCE_MS',
    defaultValue: 300,
  );

  /// Human-readable environment name, purely for diagnostics/README parity.
  /// Not required by the app's behavior - the three dart-define values above
  /// are what actually drive behavior.
  static const String environmentName = String.fromEnvironment(
    'ENV_NAME',
    defaultValue: 'development',
  );
}
