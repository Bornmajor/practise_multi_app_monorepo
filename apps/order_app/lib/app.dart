import 'package:order_app/brand/default_colors.dart';
import 'package:order_app/di/app_dependencies.dart';
import 'package:order_app/navigation/home_menu.dart';
import 'package:app_bootstrap/app_bootstrap.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// The app shell. Theme, login → home and sign-out come from the shared
/// app_bootstrap package; this file only says what makes this app different.
///
/// White-label: name, colours and optional features come from [client]
/// (`clients/<client>/client.json`). Nothing here knows which clients exist.
class OrderApp extends StatelessWidget {
  const OrderApp({
    super.key,
    required this.deps,
    this.client = ClientConfig.demo,
    this.environment,
    this.devLogin,
  });

  final AppDependencies deps;
  final ClientConfig client;
  final AppEnvironment? environment;

  /// Practice account to pre-fill. Passed only by the dev entry point.
  final DevLogin? devLogin;

  @override
  Widget build(BuildContext context) => AppShell(
    title: client.displayName,
    colors: client.brand.isComplete
        ? AppColors.fromBrand(client.brand)
        : defaultColors,
    auth: deps.auth,
    environment: environment,
    devLogin: devLogin,
    homeBuilder: (context, signOut) =>
        HomeMenu(deps: deps, client: client, onSignOut: signOut),
  );
}
