import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'credential.dart';
import 'credential_provider.dart';
import 'add_edit_credential_screen.dart';

// ponytail: full screenshot block needs native plugin; MVP uses obscureText in form
class CredentialListScreen extends ConsumerWidget {
  const CredentialListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final creds = ref.watch(credentialsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Credentials')),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => _openAddEdit(context, ref, null),
      ),
      body: creds.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (list) => list.isEmpty
            ? const Center(child: Text('No credentials yet'))
            : ListView.builder(
                itemCount: list.length,
                itemBuilder: (ctx, i) => _CredentialTile(
                  credential: list[i],
                  onEdit: () => _openAddEdit(context, ref, list[i]),
                  onDelete: () => _delete(context, ref, list[i]),
                ),
              ),
      ),
    );
  }

  void _openAddEdit(BuildContext ctx, WidgetRef ref, Credential? existing) {
    Navigator.of(ctx)
        .push(MaterialPageRoute(
          builder: (_) => AddEditCredentialScreen(existing: existing),
        ))
        .then((_) => ref.invalidate(credentialsProvider));
  }

  Future<void> _delete(BuildContext ctx, WidgetRef ref, Credential c) async {
    final ok = await showDialog<bool>(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('Delete credential?'),
        content: Text('Delete "${c.label}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(credentialRepositoryProvider).delete(c.id);
      ref.invalidate(credentialsProvider);
    }
  }
}

class _CredentialTile extends StatelessWidget {
  final Credential credential;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CredentialTile({
    required this.credential,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.key),
      title: Text(credential.label),
      subtitle: Text(credential.username),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(icon: const Icon(Icons.edit), onPressed: onEdit),
          IconButton(icon: const Icon(Icons.delete), onPressed: onDelete),
        ],
      ),
    );
  }
}
