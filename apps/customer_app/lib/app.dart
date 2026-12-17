import 'package:customer_app/brand/customer_colors.dart';
import 'package:customer_app/navigation/home_menu.dart';
import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:feature_login/feature_login.dart';
import 'package:flutter/material.dart';

/// The app shell: picks the brand colours and wires features together.
class CustomerApp extends StatelessWidget {
  const CustomerApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'customer_app',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.build(customerColors), // ← the ONLY branding difference
    home: Builder(
      builder: (context) => LoginScreen(
        role: Role.customer,
        onSignedIn: () => Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => const HomeMenu()),
        ),
      ),
    ),
  );
}
