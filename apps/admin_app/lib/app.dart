import 'package:admin_app/brand/admin_colors.dart';
import 'package:admin_app/navigation/home_menu.dart';
import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:feature_login/feature_login.dart';
import 'package:flutter/material.dart';

/// The app shell: picks the brand colours and wires features together.
class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'admin_app',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.build(adminColors), // ← the ONLY branding difference
    home: Builder(
      builder: (context) => LoginScreen(
        role: Role.admin,
        onSignedIn: () => Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => const HomeMenu()),
        ),
      ),
    ),
  );
}
