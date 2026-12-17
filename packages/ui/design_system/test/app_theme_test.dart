import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const red = AppColors(
    primary: Colors.red,
    onPrimary: Colors.white,
    secondary: Colors.black,
    onSecondary: Colors.white,
    background: Colors.white,
    surface: Colors.white,
    onSurface: Colors.black,
  );

  test('theme uses the colours the app passes in', () {
    final theme = AppTheme.build(red);
    expect(theme.colorScheme.primary, Colors.red);
    expect(theme.extension<AppColors>(), red);
  });

  test('status colours have shared defaults', () {
    expect(red.danger, const Color(0xFFC62828));
  });
}
