import 'package:courier_app/brand/courier_colors.dart';
import 'package:courier_app/di/app_dependencies.dart';
import 'package:courier_app/navigation/home_menu.dart';
import 'package:app_bootstrap/app_bootstrap.dart';
import 'package:core/core.dart';
import 'package:flutter/material.dart';

/// The app shell. Theme, login → home and sign-out come from the shared
/// app_bootstrap package; this file only says what makes this app different.
class CourierApp extends StatelessWidget {
  const CourierApp({
    super.key,
    required this.deps,
    this.environment,
    this.devLogin,
  });

  final AppDependencies deps;
  final AppEnvironment? environment;

  /// Practice account to pre-fill. Passed only by the dev entry point.
  final DevLogin? devLogin;

  @override
  Widget build(BuildContext context) => AppShell(
    title: 'Courier',
    colors: courierColors,
    auth: deps.auth,
    environment: environment,
    devLogin: devLogin,
    homeBuilder: (context, signOut) => HomeMenu(deps: deps, onSignOut: signOut),
  );
}
