import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:feature_user_management/src/data/users_repository.dart';
import 'package:feature_user_management/src/domain/group_users.dart';
import 'package:flutter/material.dart';

/// Admin-only. This class name is what we search for in the customer and
/// courier builds to PROVE it never leaks into them.
class UserManagementScreen extends StatelessWidget {
  const UserManagementScreen({super.key, required this.repository});

  final UsersRepository repository;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('User management')),
    body: AppAsyncView<List<User>>(
      load: repository.fetchUsers,
      builder: (context, users, reload) => RefreshIndicator(
        onRefresh: reload,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            for (final MapEntry(key: role, value: group) in groupUsersByRole(
              users,
            ).entries) ...[
              Text(
                '${role.name}s (${group.length})',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              for (final u in group)
                AppSectionCard(
                  icon: Icons.person,
                  title: u.name,
                  subtitle: 'ID ${u.id}',
                ),
              const SizedBox(height: AppSpacing.md),
            ],
          ],
        ),
      ),
    ),
  );
}
