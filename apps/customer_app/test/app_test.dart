import 'package:customer_app/app.dart';
import 'package:customer_app/brand/customer_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('starts on login and uses its own brand colour', (tester) async {
    await tester.pumpWidget(const CustomerApp());

    expect(find.text('Sign in (fake)'), findsOneWidget);
    final theme = Theme.of(tester.element(find.byType(Scaffold)));
    expect(theme.colorScheme.primary, customerColors.primary);
  });

  testWidgets('sign in opens the home menu', (tester) async {
    await tester.pumpWidget(const CustomerApp());
    await tester.tap(find.text('Sign in (fake)'));
    await tester.pumpAndSettle();

    expect(find.text('customer_app'), findsOneWidget);
  });
}
