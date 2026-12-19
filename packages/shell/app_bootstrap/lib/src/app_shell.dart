import 'package:auth/auth.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:feature_login/feature_login.dart';
import 'package:flutter/material.dart';

/// A practice account to pre-fill on the login screen. Only `main_dev.dart`
/// should pass one, so staging and prod builds never contain test accounts.
class DevLogin {
  const DevLogin({required this.email, required this.password});

  final String email;
  final String password;
}

/// The shared app shell: theme from the app's colours, then
/// login → home, and back to login on sign-out.
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.title,
    required this.colors,
    required this.auth,
    required this.homeBuilder,
    this.environment,
    this.devLogin,
  });

  final String title;
  final AppColors colors;

  /// Already set up for the app's role by the app's composition root.
  final AuthRepository auth;

  /// Builds the app's home screen. Call `signOut` to return to login.
  final Widget Function(BuildContext context, VoidCallback signOut) homeBuilder;

  /// When set and not prod, a corner banner shows the environment name.
  final AppEnvironment? environment;
  final DevLogin? devLogin;

  @override
  Widget build(BuildContext context) {
    final env = environment;
    return MaterialApp(
      title: title,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(colors),
      builder: env == null || env.isProd
          ? null
          : (context, child) => Banner(
              message: env.name.toUpperCase(),
              location: BannerLocation.topEnd,
              child: child,
            ),
      home: _LoginPage(shell: this),
    );
  }
}

class _LoginPage extends StatelessWidget {
  const _LoginPage({required this.shell});

  final AppShell shell;

  @override
  Widget build(BuildContext context) => LoginScreen(
    auth: shell.auth,
    initialEmail: shell.devLogin?.email ?? '',
    initialPassword: shell.devLogin?.password ?? '',
    onSignedIn: () => Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (homeContext) => shell.homeBuilder(homeContext, () {
          shell.auth.signOut();
          Navigator.of(homeContext).pushReplacement(
            MaterialPageRoute<void>(builder: (_) => _LoginPage(shell: shell)),
          );
        }),
      ),
    ),
  );
}
