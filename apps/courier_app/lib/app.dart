import 'package:courier_app/brand/courier_colors.dart';
import 'package:courier_app/di/app_dependencies.dart';
import 'package:courier_app/navigation/home_menu.dart';
import 'package:design_system/design_system.dart';
import 'package:fake_backend/fake_backend.dart';
import 'package:feature_login/feature_login.dart';
import 'package:flutter/material.dart';

/// The app shell: brand colours + the login → home flow.
class CourierApp extends StatelessWidget {
  const CourierApp({super.key, required this.deps});

  final AppDependencies deps;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'courier_app',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.build(courierColors), // ← the ONLY branding difference
    home: LoginPage(deps: deps),
  );
}

/// Login, then home. Signing out comes back here.
class LoginPage extends StatelessWidget {
  const LoginPage({super.key, required this.deps});

  final AppDependencies deps;

  @override
  Widget build(BuildContext context) => LoginScreen(
    auth: deps.auth,
    // Dev convenience: a FAKE practice account. Moves to main_dev in Phase 5.
    initialEmail: SeedAccounts.courierEmail,
    initialPassword: SeedAccounts.password,
    onSignedIn: () => Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => HomeMenu(
          deps: deps,
          onSignOut: (homeContext) {
            deps.auth.signOut();
            Navigator.of(homeContext).pushReplacement(
              MaterialPageRoute<void>(builder: (_) => LoginPage(deps: deps)),
            );
          },
        ),
      ),
    ),
  );
}
