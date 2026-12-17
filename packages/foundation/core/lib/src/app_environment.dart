/// The contract every app fills in for its environment (dev / staging / prod).
/// Values come from the APP (later via --dart-define-from-file), never from here.
/// Only PUBLIC values belong here – anything shipped in an app can be extracted.
class AppEnvironment {
  const AppEnvironment({required this.name, required this.apiBaseUrl});

  final String name;
  final String apiBaseUrl;
}
