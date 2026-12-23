import 'package:api_client/api_client.dart';
import 'package:core/core.dart';
import 'package:order_app/app.dart';
import 'package:order_app/di/app_dependencies.dart';
import 'package:flutter/material.dart';

// STAGING entry point: real server over HTTP, URL from config/staging.json.
// No fake backend, no practice account.
//
//   flutter run --flavor <client>Staging -t lib/main_staging.dart --dart-define-from-file=config/staging.json \
//     --dart-define-from-file=clients/<client>/client.json
void main() {
  final environment = AppEnvironment.fromDefines();
  runApp(
    OrderApp(
      deps: AppDependencies(HttpTransport(baseUrl: environment.apiBaseUrl)),
      client: ClientConfig.fromDefines(),
      environment: environment,
    ),
  );
}
