import 'package:app_bootstrap/app_bootstrap.dart';
import 'package:core/core.dart';
import 'package:customer_app/app.dart';
import 'package:customer_app/di/app_dependencies.dart';
import 'package:fake_backend/fake_backend.dart';
import 'package:flutter/material.dart';

// DEV entry point: in-memory fake backend + a pre-filled practice account.
// This is the ONLY file in the app that imports fake_backend, so staging and
// prod builds contain no fake server and no test accounts.
//
//   flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=config/dev.json
void main() => runApp(
  CustomerApp(
    deps: AppDependencies(FakeBackend()),
    environment: AppEnvironment.fromDefines(),
    devLogin: const DevLogin(
      email: SeedAccounts.otherCustomerEmail,
      password: SeedAccounts.password,
    ),
  ),
);
