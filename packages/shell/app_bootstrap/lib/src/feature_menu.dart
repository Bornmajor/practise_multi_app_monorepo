import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Opens [screen] on top of the current one.
void openScreen(BuildContext context, Widget screen) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

/// One card on the home menu. The app decides what [onTap] opens.
class MenuEntry {
  const MenuEntry({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final void Function(BuildContext context) onTap;
}

/// The shared home screen: greeting, sign-out button, and the app's feature
/// cards. The app only supplies the [entries].
class FeatureMenu extends StatelessWidget {
  const FeatureMenu({
    super.key,
    required this.userName,
    required this.onSignOut,
    required this.entries,
  });

  final String userName;
  final VoidCallback onSignOut;
  final List<MenuEntry> entries;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text('Hi, $userName'),
      actions: [
        IconButton(
          tooltip: 'Sign out',
          icon: const Icon(Icons.logout),
          onPressed: onSignOut,
        ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        for (final entry in entries)
          AppSectionCard(
            icon: entry.icon,
            title: entry.title,
            subtitle: entry.subtitle,
            onTap: () => entry.onTap(context),
          ),
      ],
    ),
  );
}
