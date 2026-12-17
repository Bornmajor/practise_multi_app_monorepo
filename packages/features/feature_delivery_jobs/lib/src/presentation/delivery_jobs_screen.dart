import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Placeholder – real UI and logic arrive in a later phase.
class DeliveryJobsScreen extends StatelessWidget {
  const DeliveryJobsScreen({super.key, this.onNext});

  /// Where to go next is decided by the APP SHELL, not by this feature.
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Delivery jobs')),
    body: Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.delivery_dining,
            size: 64,
            color: context.appColors.primary,
          ),
          const SizedBox(height: AppSpacing.md),
          const Text(
            'Courier-only: jobs waiting to be accepted.',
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
