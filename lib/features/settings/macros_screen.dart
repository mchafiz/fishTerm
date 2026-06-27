import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../keyboard/macro.dart';
import '../keyboard/macro_provider.dart';

class MacrosScreen extends ConsumerWidget {
  const MacrosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final macros = ref.watch(macrosProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Macros')),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => _showAddMacro(context, ref),
      ),
      body: macros.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) => list.isEmpty
            ? const Center(child: Text('No macros yet'))
            : ListView.builder(
                itemCount: list.length,
                itemBuilder: (ctx, i) => ListTile(
                  title: Text(list[i].label),
                  subtitle: Text(list[i].content, overflow: TextOverflow.ellipsis),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () async {
                      await ref.read(macroRepositoryProvider).delete(list[i].id);
                      ref.invalidate(macrosProvider);
                    },
                  ),
                ),
              ),
      ),
    );
  }

  Future<void> _showAddMacro(BuildContext ctx, WidgetRef ref) async {
    final labelCtrl = TextEditingController();
    final contentCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('Add macro'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: labelCtrl,
                decoration: const InputDecoration(labelText: 'Label')),
            const SizedBox(height: 8),
            TextField(
                controller: contentCtrl,
                decoration: const InputDecoration(labelText: 'Command/text')),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save')),
        ],
      ),
    );
    if (ok == true &&
        labelCtrl.text.trim().isNotEmpty &&
        contentCtrl.text.isNotEmpty) {
      await ref.read(macroRepositoryProvider).save(
            Macro.create(
                label: labelCtrl.text.trim(), content: contentCtrl.text),
          );
      ref.invalidate(macrosProvider);
    }
    labelCtrl.dispose();
    contentCtrl.dispose();
  }
}
