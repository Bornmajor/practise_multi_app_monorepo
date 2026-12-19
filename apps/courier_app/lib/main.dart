import 'package:courier_app/app.dart';
import 'package:courier_app/di/app_dependencies.dart';
import 'package:flutter/material.dart';

// Entry point. Phase 5 splits this into main_dev / main_staging / main_prod.
void main() => runApp(CourierApp(deps: AppDependencies()));
