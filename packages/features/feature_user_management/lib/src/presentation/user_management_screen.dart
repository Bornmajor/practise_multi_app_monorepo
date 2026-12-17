import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';

/// Admin-only. This class name is what we will search for in the customer
/// and courier builds later to PROVE it never leaks into them.
class UserManagementScreen extends StatelessWidget {
  const UserManagementScreen({super.key});

  static const _sample = [
    User(id: '1', name: 'Amina', role: Role.customer),
    User(id: '2', name: 'Baraka', role: Role.courier),
    User(id: '3', name: 'Chausiku', role: Role.admin),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('User management')),
    body: ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        for (final u in _sample)
          AppSectionCard(
            icon: Icons.person,
            title: u.name,
            subtitle: 'Role: ${u.role.name}',
          ),
      ],
    ),
  );
}
