/// WHO this build is for (white-label): one client business per build.
///
/// [AppEnvironment] says WHERE (which server); [ClientConfig] says WHO.
/// Values come from the APP via
/// `--dart-define-from-file=clients/<client>/client.json`, so each build holds
/// only its own client's values as compile-time constants. Never load every
/// client's file at runtime: that would ship all clients inside every app.
///
/// Only PUBLIC values belong here, anything shipped in an app can be extracted.
class ClientConfig {
  const ClientConfig({
    required this.id,
    required this.displayName,
    required this.tenantId,
    this.features = const {},
    this.brand = const ClientBrand(),
  });

  /// Reads the `CLIENT_*` and `BRAND_*` values passed at build time.
  /// Without a client file it falls back to [demo].
  factory ClientConfig.fromDefines() {
    const id = String.fromEnvironment('CLIENT_ID');
    if (id.isEmpty) return demo;
    return ClientConfig(
      id: id,
      displayName: const String.fromEnvironment('CLIENT_NAME'),
      tenantId: const String.fromEnvironment('TENANT_ID'),
      features: parseFeatures(const String.fromEnvironment('CLIENT_FEATURES')),
      brand: const ClientBrand(
        primary: String.fromEnvironment('BRAND_PRIMARY'),
        onPrimary: String.fromEnvironment('BRAND_ON_PRIMARY'),
        secondary: String.fromEnvironment('BRAND_SECONDARY'),
        onSecondary: String.fromEnvironment('BRAND_ON_SECONDARY'),
        background: String.fromEnvironment('BRAND_BACKGROUND'),
        surface: String.fromEnvironment('BRAND_SURFACE'),
        onSurface: String.fromEnvironment('BRAND_ON_SURFACE'),
      ),
    );
  }

  /// Used when no client file is passed (plain `flutter run`, tests).
  /// Not a real client: the app keeps its own default look.
  static const demo = ClientConfig(
    id: 'demo',
    displayName: 'Customer',
    tenantId: 'demo',
    features: {ClientFeatures.orderTracking},
  );

  /// Stable id, same as the client folder name. Never compare it in code
  /// (`if (client.id == ...)`): use [features] instead.
  final String id;

  /// Shown as the app title.
  final String displayName;

  /// Sent to the backend, which scopes all data by it.
  final String tenantId;

  /// Optional features switched on for this client (see [ClientFeatures]).
  /// Hidden is not removed: the code still ships, so the backend must also
  /// refuse a feature the client does not have.
  final Set<String> features;

  final ClientBrand brand;

  bool has(String feature) => features.contains(feature);

  /// `"order_tracking, loyalty"` → `{order_tracking, loyalty}`.
  static Set<String> parseFeatures(String raw) => {
    for (final f in raw.split(',')) f.trim(),
  }..remove('');
}

/// Names of the optional features a client can switch on. A typo in
/// `client.json` simply leaves the feature off.
abstract final class ClientFeatures {
  static const orderTracking = 'order_tracking';
}

/// A client's colours as hex strings (`#RRGGBB`). Pure data: the design system
/// turns them into Flutter colours (`AppColors.fromBrand`).
class ClientBrand {
  const ClientBrand({
    this.primary = '',
    this.onPrimary = '',
    this.secondary = '',
    this.onSecondary = '',
    this.background = '',
    this.surface = '',
    this.onSurface = '',
  });

  final String primary;
  final String onPrimary;
  final String secondary;
  final String onSecondary;
  final String background;
  final String surface;
  final String onSurface;

  /// True when every colour is set, so the app can use it instead of its
  /// default look.
  bool get isComplete => [
    primary,
    onPrimary,
    secondary,
    onSecondary,
    background,
    surface,
    onSurface,
  ].every((c) => c.isNotEmpty);
}
