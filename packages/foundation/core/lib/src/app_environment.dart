/// The contract every app fills in for its environment (dev / staging / prod).
/// Values come from the APP via `--dart-define-from-file=config/<env>.json`,
/// never from here.
/// Only PUBLIC values belong here – anything shipped in an app can be extracted.
class AppEnvironment {
  const AppEnvironment({required this.name, required this.apiBaseUrl});

  /// Reads `ENV_NAME` and `API_BASE_URL` passed at build time, e.g.
  /// `flutter run --dart-define-from-file=config/dev.json`.
  /// Without them it falls back to `dev` with no URL.
  factory AppEnvironment.fromDefines() => const AppEnvironment(
    name: String.fromEnvironment('ENV_NAME', defaultValue: 'dev'),
    apiBaseUrl: String.fromEnvironment('API_BASE_URL'),
  );

  final String name;
  final String apiBaseUrl;

  bool get isProd => name == 'prod';
}
