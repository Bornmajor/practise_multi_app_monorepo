import 'package:customer_app/app.dart';
import 'package:customer_app/brand/customer_colors.dart';
import 'package:customer_app/di/app_dependencies.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget app() => CustomerApp(deps: AppDependencies(latency: Duration.zero));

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
  });
}
