import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';

/// Shared by all three apps. It does not know WHICH app it runs in:
/// the shell passes the [role] and decides what happens [onSignedIn].
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key, required this.role, required this.onSignedIn});

  final Role role;
  final VoidCallback onSignedIn;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Sign in')),
    body: Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.lock_outline, size: 64, color: context.appColors.primary),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Signing in as ${role.name}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppPrimaryButton(label: 'Sign in (fake)', onPressed: onSignedIn),
        ],
      ),
    ),
  );
}
