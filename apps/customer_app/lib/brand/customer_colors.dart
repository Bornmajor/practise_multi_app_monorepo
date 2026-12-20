import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// The default look, used when a build has no client file (the `demo` client).
/// Real clients bring their own colours in `clients/<client>/client.json`.
/// It lives in the APP (not in design_system), so the design system stays
/// brand-neutral.
/// Warm orange – appetite / food delivery feel.
const customerColors = AppColors(
  primary: Color(0xFFE65100),
  onPrimary: Colors.white,
  secondary: Color(0xFF6D4C41),
  onSecondary: Colors.white,
  background: Color(0xFFFFF8F1),
  surface: Colors.white,
  onSurface: Color(0xFF3E2723),
);
