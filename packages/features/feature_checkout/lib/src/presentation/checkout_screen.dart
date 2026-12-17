import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Placeholder – real UI and logic arrive in a later phase.
class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key, this.onNext});

  /// Where to go next is decided by the APP SHELL, not by this feature.
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Checkout')),
    body: Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.payment, size: 64, color: context.appColors.primary),
          const SizedBox(height: AppSpacing.md),
          const Text(
            'Customer-only: pay for the order.',
            textAlign: TextAlign.center,
          ),
          if (onNext != null) ...[
            const SizedBox(height: AppSpacing.lg),
            AppPrimaryButton(label: 'Continue', onPressed: onNext),
          ],
        ],
      ),
    ),
  );
}
