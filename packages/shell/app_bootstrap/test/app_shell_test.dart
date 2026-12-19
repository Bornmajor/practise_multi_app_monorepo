import 'package:api_client/api_client.dart';
import 'package:app_bootstrap/app_bootstrap.dart';
import 'package:auth/auth.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:fake_backend/fake_backend.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const colors = AppColors(
    primary: Colors.green,
    onPrimary: Colors.white,
    secondary: Colors.black,
    onSecondary: Colors.white,
    background: Colors.white,
    surface: Colors.white,
    onSurface: Colors.black,
  );

  Widget shell({AppEnvironment? environment}) {
    final auth = AuthRepository(
      api: ApiClient(transport: FakeBackend(latency: Duration.zero)),
      appRole: Role.customer,
    );
    return AppShell(
      title: 'Test',
      colors: colors,
      auth: auth,
      environment: environment,
      devLogin: const DevLogin(
        email: SeedAccounts.customerEmail,
        password: SeedAccounts.password,
      ),
      homeBuilder: (context, signOut) => FeatureMenu(
        userName: auth.currentUser?.name ?? '',
        onSignOut: signOut,
        entries: const [],
      ),
    );
  }

  testWidgets('login → home → sign out → login', (tester) async {
    await tester.pumpWidget(shell());
    expect(
      Theme.of(tester.element(find.byType(Scaffold))).colorScheme.primary,
      Colors.green,
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Hi, '), findsOneWidget);

    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
  });

  testWidgets('shows an environment banner, except in prod', (tester) async {
    await tester.pumpWidget(
      shell(
        environment: const AppEnvironment(name: 'dev', apiBaseUrl: ''),
      ),
    );
    expect(find.byType(Banner), findsOneWidget);

    await tester.pumpWidget(
      shell(
        environment: const AppEnvironment(name: 'prod', apiBaseUrl: ''),
      ),
    );
    expect(find.byType(Banner), findsNothing);
  });
}
