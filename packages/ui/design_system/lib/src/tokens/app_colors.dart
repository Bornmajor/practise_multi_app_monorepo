import 'package:core/core.dart';
import 'package:flutter/material.dart';

/// The colour contract every app must fill in.
///
/// Brand colours change per app. Status colours (success/warning/danger) have
/// shared defaults so "error" looks like an error in every app – an app may
/// still override them.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.onSecondary,
    required this.background,
    required this.surface,
    required this.onSurface,
    this.success = const Color(0xFF2E7D32),
    this.warning = const Color(0xFFF9A825),
    this.danger = const Color(0xFFC62828),
  });

  /// Builds a palette from a white-label client's hex colours (`#RRGGBB`).
  /// The values come from the app's `clients/<client>/client.json`; the design
  /// system only knows how to read them, never which clients exist.
  factory AppColors.fromBrand(ClientBrand brand) => AppColors(
    primary: hexColor(brand.primary),
    onPrimary: hexColor(brand.onPrimary),
    secondary: hexColor(brand.secondary),
    onSecondary: hexColor(brand.onSecondary),
    background: hexColor(brand.background),
    surface: hexColor(brand.surface),
    onSurface: hexColor(brand.onSurface),
  );

  /// `#E65100` or `E65100` → opaque colour. Throws [FormatException] on bad
  /// input, so a typo in a client file fails at startup instead of shipping.
  static Color hexColor(String hex) {
    final digits = hex.startsWith('#') ? hex.substring(1) : hex;
    final value = digits.length == 6 ? int.tryParse(digits, radix: 16) : null;
    if (value == null) throw FormatException('Not a #RRGGBB colour', hex);
    return Color(0xFF000000 | value);
  }

  final Color primary;
  final Color onPrimary;
  final Color secondary;
  final Color onSecondary;
  final Color background;
  final Color surface;
  final Color onSurface;
  final Color success;
  final Color warning;
  final Color danger;

  @override
  AppColors copyWith({
    Color? primary,
    Color? onPrimary,
    Color? secondary,
    Color? onSecondary,
    Color? background,
    Color? surface,
    Color? onSurface,
    Color? success,
    Color? warning,
    Color? danger,
  }) => AppColors(
    primary: primary ?? this.primary,
    onPrimary: onPrimary ?? this.onPrimary,
    secondary: secondary ?? this.secondary,
    onSecondary: onSecondary ?? this.onSecondary,
    background: background ?? this.background,
    surface: surface ?? this.surface,
    onSurface: onSurface ?? this.onSurface,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    danger: danger ?? this.danger,
  );

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      onSecondary: Color.lerp(onSecondary, other.onSecondary, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      onSurface: Color.lerp(onSurface, other.onSurface, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
    );
  }
}

/// `context.appColors.primary` – how features read colours.
/// Features must use this (or Theme.of(context).colorScheme), NEVER hard-coded
/// Color(0xFF...) values, otherwise per-app branding breaks.
extension AppColorsX on BuildContext {
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}
