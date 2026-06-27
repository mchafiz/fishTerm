import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.key),
            title: const Text('Credentials'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/credentials'),
          ),
          ListTile(
            leading: const Icon(Icons.bookmarks),
            title: const Text('Macros'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/macros'),
          ),
          ListTile(
            leading: const Icon(Icons.keyboard),
            title: const Text('Keyboard Layout'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/keyboard-layout'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.import_export),
            title: const Text('Import / Export'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/import-export'),
          ),
        ],
      ),
    );
  }
}
