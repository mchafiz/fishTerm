import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'host.dart';
import 'host_provider.dart';
import 'add_edit_host_screen.dart';

class HostListScreen extends ConsumerWidget {
  const HostListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hosts = ref.watch(hostsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('fishTerm'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => _openAddEdit(context, ref, null),
      ),
      body: hosts.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (list) => list.isEmpty
            ? const Center(
                child: Text('No hosts yet.\nTap + to add one.',
                    textAlign: TextAlign.center))
            : ListView.builder(
                itemCount: list.length,
                itemBuilder: (ctx, i) => _HostTile(
                  host: list[i],
                  onConnect: () => _connect(context, ref, list[i]),
                  onEdit: () => _openAddEdit(context, ref, list[i]),
                  onDelete: () => _delete(context, ref, list[i]),
                ),
              ),
      ),
    );
  }

  // ponytail: connect wired in Task 8 when session provider is available
  Future<void> _connect(BuildContext ctx, WidgetRef ref, Host host) async {
    ctx.push('/terminal', extra: host);
  }

  void _openAddEdit(BuildContext ctx, WidgetRef ref, Host? existing) {
    Navigator.of(ctx)
        .push(MaterialPageRoute(
          builder: (_) => AddEditHostScreen(existing: existing),
        ))
        .then((_) => ref.invalidate(hostsProvider));
  }

  Future<void> _delete(BuildContext ctx, WidgetRef ref, Host h) async {
    final ok = await showDialog<bool>(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('Delete host?'),
        content: Text('Delete "${h.alias}"?'),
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
      await ref.read(hostRepositoryProvider).delete(h.id);
      ref.invalidate(hostsProvider);
    }
  }
}

class _HostTile extends StatelessWidget {
  final Host host;
  final VoidCallback onConnect;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _HostTile({
    required this.host,
    required this.onConnect,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(host.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        onDelete();
        return false;
      },
      child: ListTile(
        leading: const Icon(Icons.terminal),
        title: Text(host.alias),
        subtitle: Text('${host.username}@${host.hostname}:${host.port}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(icon: const Icon(Icons.edit), onPressed: onEdit),
            IconButton(icon: const Icon(Icons.play_arrow), onPressed: onConnect),
          ],
        ),
      ),
    );
  }
}
