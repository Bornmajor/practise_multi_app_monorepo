import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:feature_delivery_jobs/src/data/delivery_jobs_repository.dart';
import 'package:feature_delivery_jobs/src/domain/courier_action.dart';
import 'package:flutter/material.dart';

/// Two lists: jobs I'm working on (with the next action), and open jobs.
class DeliveryJobsScreen extends StatelessWidget {
  const DeliveryJobsScreen({super.key, required this.repository});

  final DeliveryJobsRepository repository;

  Future<Result<(List<Order>, List<Order>)>> _load() async {
    final active = await repository.activeJobs();
    final open = await repository.openJobs();
    return switch ((active, open)) {
      (Success(value: final a), Success(value: final o)) => Success((a, o)),
      (final Failure f, _) ||
      (_, final Failure f) => Failure(f.message, statusCode: f.statusCode),
    };
  }

  /// Runs an action, shows the outcome, then reloads the lists.
  Future<void> _run(
    BuildContext context,
    Future<Result<Order>> action,
    String successText,
    Future<void> Function() reload,
  ) async {
    final result = await action;
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          Success() => successText,
          Failure(:final message) => message,
        }),
      ),
    );
    await reload();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Delivery jobs')),
    body: AppAsyncView<(List<Order>, List<Order>)>(
      load: _load,
      builder: (context, data, reload) {
        final (active, open) = data;
        return RefreshIndicator(
          onRefresh: reload,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Text('My jobs', style: Theme.of(context).textTheme.titleMedium),
              if (active.isEmpty) const ListTile(title: Text('None yet.')),
              for (final o in active)
                Card(
                  child: ListTile(
                    title: Text('Order ${o.id} · ${o.status.name}'),
                    subtitle: Text('${o.items.length} item(s)'),
                    trailing: switch (nextCourierAction(o.status)) {
                      null => null,
                      final action => FilledButton(
                        // The theme makes buttons full-width; in a list row
                        // trailing slot it must stay compact.
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 40),
                        ),
                        onPressed: () => _run(
                          context,
                          repository.updateStatus(o.id, action.next),
                          'Order ${o.id}: ${action.next.name}',
                          reload,
                        ),
                        child: Text(action.label),
                      ),
                    },
                  ),
                ),
              const SizedBox(height: AppSpacing.lg),
              Text('Open jobs', style: Theme.of(context).textTheme.titleMedium),
              if (open.isEmpty) const ListTile(title: Text('No open jobs.')),
              for (final o in open)
                Card(
                  child: ListTile(
                    title: Text('Order ${o.id} · ${formatCents(o.totalCents)}'),
                    subtitle: Text(o.status.name),
                    trailing: OutlinedButton(
                      onPressed: () => _run(
                        context,
                        repository.accept(o.id),
                        'Job ${o.id} accepted',
                        reload,
                      ),
                      child: const Text('Accept'),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    ),
  );
}
