import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// This app's palette. It lives in the APP (not in design_system), so the
/// design system stays brand-neutral and other apps never ship these values.
/// Deep indigo + slate – serious, internal-tool feel.
const adminColors = AppColors(
  primary: Color(0xFF283593),
  onPrimary: Colors.white,
  secondary: Color(0xFF546E7A),
  onSecondary: Colors.white,
  background: Color(0xFFF4F5FA),
  surface: Colors.white,
  onSurface: Color(0xFF1A1C2E),
);
