import 'package:courier_app/brand/courier_colors.dart';
import 'package:courier_app/navigation/home_menu.dart';
import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:feature_login/feature_login.dart';
import 'package:flutter/material.dart';

/// The app shell: picks the brand colours and wires features together.
class CourierApp extends StatelessWidget {
  const CourierApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'courier_app',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.build(courierColors), // ← the ONLY branding difference
    home: Builder(
      builder: (context) => LoginScreen(
        role: Role.courier,
        onSignedIn: () => Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => const HomeMenu()),
        ),
      ),
    ),
  );
}
