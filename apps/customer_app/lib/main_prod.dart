import 'package:api_client/api_client.dart';
import 'package:core/core.dart';
import 'package:customer_app/app.dart';
import 'package:customer_app/di/app_dependencies.dart';
import 'package:flutter/material.dart';

// PROD entry point: real server over HTTP, URL from config/prod.json.
// No fake backend, no practice account.
//
//   flutter run --flavor prod -t lib/main_prod.dart --dart-define-from-file=config/prod.json \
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
