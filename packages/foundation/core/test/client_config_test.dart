import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  test('without a client file the build falls back to the demo client', () {
    // Tests run without --dart-define-from-file, so no CLIENT_ID is set.
    final client = ClientConfig.fromDefines();
    expect(client.id, 'demo');
    expect(client.has(ClientFeatures.orderTracking), isTrue);
    expect(client.brand.isComplete, isFalse);
  });

  test('features are read from a comma-separated list', () {
    expect(ClientConfig.parseFeatures(' order_tracking, loyalty ,'), {
      'order_tracking',
      'loyalty',
    });
    expect(ClientConfig.parseFeatures(''), isEmpty);
  });

  test('a brand is complete only when every colour is set', () {
    const half = ClientBrand(primary: '#000000');
    const full = ClientBrand(
      primary: '#000000',
      onPrimary: '#FFFFFF',
      secondary: '#111111',
      onSecondary: '#FFFFFF',
      background: '#FAFAFA',
      surface: '#FFFFFF',
      onSurface: '#222222',
    );
    expect(half.isComplete, isFalse);
    expect(full.isComplete, isTrue);
  });
}
