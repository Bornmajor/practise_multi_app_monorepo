import 'package:api_client/api_client.dart';
import 'package:core/core.dart';
import 'package:customer_app/app.dart';
import 'package:customer_app/di/app_dependencies.dart';
import 'package:flutter/material.dart';

// STAGING entry point: real server over HTTP, URL from config/staging.json.
// No fake backend, no practice account.
//
//   flutter run --flavor staging -t lib/main_staging.dart --dart-define-from-file=config/staging.json \
//     --dart-define-from-file=clients/<client>/client.json
void main() {
  final environment = AppEnvironment.fromDefines();
  runApp(
    CustomerApp(
      deps: AppDependencies(HttpTransport(baseUrl: environment.apiBaseUrl)),
      client: ClientConfig.fromDefines(),
      environment: environment,
    ),
  );
}
