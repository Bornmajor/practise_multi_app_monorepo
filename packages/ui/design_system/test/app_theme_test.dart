import 'package:core/core.dart';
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

  test('a client brand is read from hex colours', () {
    final colors = AppColors.fromBrand(
      const ClientBrand(
        primary: '#E65100',
        onPrimary: 'FFFFFF',
        secondary: '#6D4C41',
        onSecondary: '#FFFFFF',
        background: '#FFF8F1',
        surface: '#FFFFFF',
        onSurface: '#3E2723',
      ),
    );
    expect(colors.primary, const Color(0xFFE65100));
    expect(colors.onPrimary, Colors.white);
  });

  test('a bad hex colour fails loudly', () {
    expect(() => AppColors.hexColor('#12345'), throwsFormatException);
    expect(() => AppColors.hexColor('orange'), throwsFormatException);
  });

  test('status colours have shared defaults', () {
    expect(red.danger, const Color(0xFFC62828));
  });
}
