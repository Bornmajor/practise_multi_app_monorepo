import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// This app's palette. It lives in the APP (not in design_system), so the
/// design system stays brand-neutral and other apps never ship these values.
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
