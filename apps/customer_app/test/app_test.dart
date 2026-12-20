import 'package:app_bootstrap/app_bootstrap.dart';
import 'package:core/core.dart';
import 'package:customer_app/app.dart';
import 'package:customer_app/brand/customer_colors.dart';
import 'package:customer_app/di/app_dependencies.dart';
import 'package:fake_backend/fake_backend.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget app({ClientConfig client = ClientConfig.demo}) => CustomerApp(
    deps: AppDependencies(FakeBackend(latency: Duration.zero)),
    client: client,
    devLogin: const DevLogin(
      email: SeedAccounts.otherCustomerEmail,
      password: SeedAccounts.password,
    ),
  );

  // A made-up client, built in the test so no real client id appears in code.
  const testClient = ClientConfig(
    id: 'test_client',
    displayName: 'Test Bistro',
    tenantId: 'tenant_test',
    brand: ClientBrand(
      primary: '#0B6E8A',
      onPrimary: '#FFFFFF',
      secondary: '#F2A65A',
      onSecondary: '#14262E',
      background: '#F2F8FA',
      surface: '#FFFFFF',
      onSurface: '#14262E',
    ),
  );

  testWidgets('starts on login with its own brand colour', (tester) async {
    await tester.pumpWidget(app());
    expect(find.text('Sign in'), findsWidgets);
    final theme = Theme.of(tester.element(find.byType(Scaffold)));
    expect(theme.colorScheme.primary, customerColors.primary);
  });

  testWidgets('signs in with the practice account and reaches home', (
    tester,
  ) async {
    await tester.pumpWidget(app());
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Hi, '), findsOneWidget);
    expect(find.text('My orders'), findsOneWidget);
  });

  testWidgets('a client brings its own name and colours', (tester) async {
    await tester.pumpWidget(app(client: testClient));
    final material = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(material.title, 'Test Bistro');
    final theme = Theme.of(tester.element(find.byType(Scaffold)));
    expect(theme.colorScheme.primary, const Color(0xFF0B6E8A));
  });

  testWidgets('an optional feature is hidden for a client without it', (
    tester,
  ) async {
    await tester.pumpWidget(app(client: testClient));
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Catalog'), findsOneWidget);
    expect(find.text('My orders'), findsNothing);
  });
}
