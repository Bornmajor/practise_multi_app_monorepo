import 'package:core/core.dart';
import 'package:design_system/src/tokens/app_colors.dart';
import 'package:design_system/src/tokens/app_spacing.dart';
import 'package:flutter/material.dart';

/// Loads data once and shows loading → error (with retry) → content.
///
/// Every feature screen uses this, so loading and error states look and behave
/// the same in all apps, and no feature re-implements them.
///
/// ```dart
///   AppAsyncView<List<Product>>(
///     load: repository.fetchProducts,
///     builder: (context, products, reload) => ...,
///   )
/// ```
class AppAsyncView<T> extends StatefulWidget {
  const AppAsyncView({super.key, required this.load, required this.builder});

  final Future<Result<T>> Function() load;

  /// [reload] fetches again – use it for pull-to-refresh or after an action.
  final Widget Function(
    BuildContext context,
    T data,
    Future<void> Function() reload,
  )
  builder;

  @override
  State<AppAsyncView<T>> createState() => _AppAsyncViewState<T>();
}

class _AppAsyncViewState<T> extends State<AppAsyncView<T>> {
  late Future<Result<T>> _future = widget.load();

  Future<void> _reload() async {
    final next = widget.load();
    setState(() => _future = next);
    await next;
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Result<T>>(
    future: _future,
    builder: (context, snapshot) => switch (snapshot.data) {
      null => const Center(child: CircularProgressIndicator()),
      Failure(:final message) => _ErrorView(message: message, onRetry: _reload),
      Success(:final value) => widget.builder(context, value, _reload),
    },
  );
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, size: 48, color: context.appColors.danger),
          const SizedBox(height: AppSpacing.sm),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    ),
  );
}
