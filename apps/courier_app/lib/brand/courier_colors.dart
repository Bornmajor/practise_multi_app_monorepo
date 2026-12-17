import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// This app's palette. It lives in the APP (not in design_system), so the
/// design system stays brand-neutral and other apps never ship these values.
/// Teal + amber – on-the-road, high-visibility feel.
const courierColors = AppColors(
  primary: Color(0xFF00796B),
  onPrimary: Colors.white,
  secondary: Color(0xFFFFB300),
  onSecondary: Colors.black,
  background: Color(0xFFF1F8F6),
  surface: Colors.white,
  onSurface: Color(0xFF263238),
);
