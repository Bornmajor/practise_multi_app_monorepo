import 'package:app_bootstrap/app_bootstrap.dart';
import 'package:courier_app/app.dart';
import 'package:courier_app/di/app_dependencies.dart';
import 'package:fake_backend/fake_backend.dart';
import 'package:flutter/material.dart';

// Entry point. This app has no flavors yet, so it always runs against the
// fake backend. customer_app shows the dev / staging / prod setup
// (docs/flavors.md); copy it here when this app needs it.
void main() => runApp(
  CourierApp(
    deps: AppDependencies(FakeBackend()),
    devLogin: const DevLogin(
      email: SeedAccounts.courierEmail,
      password: SeedAccounts.password,
    ),
  ),
);
