import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../keyboard/macro.dart';
import '../keyboard/macro_provider.dart';

class KeyboardLayoutScreen extends ConsumerStatefulWidget {
  const KeyboardLayoutScreen({super.key});

  @override
  ConsumerState<KeyboardLayoutScreen> createState() => _State();
}

class _State extends ConsumerState<KeyboardLayoutScreen> {
  List<String>? _keys;

  @override
  void initState() {
    super.initState();
    ref.read(macroRepositoryProvider).getLayout().then((keys) {
      if (mounted) setState(() => _keys = keys);
    });
  }

  @override
  Widget build(BuildContext context) {
    final keys = _keys;
    if (keys == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Keyboard Layout'),
        actions: [
          IconButton(
            icon: const Icon(Icons.restore),
            onPressed: () => setState(() => _keys = [...defaultKeybarKeys]),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => _addKey(keys),
      ),
      body: ReorderableListView.builder(
        itemCount: keys.length,
        onReorderItem: (oldIdx, newIdx) {
          final moved = keys.removeAt(oldIdx);
          keys.insert(newIdx, moved);
          setState(() {});
          ref.read(macroRepositoryProvider).saveLayout(keys);
          ref.invalidate(keybarLayoutProvider);
        },
        itemBuilder: (ctx, i) => ListTile(
          key: Key('key_$i'),
          title: Text(keys[i]),
          trailing: IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () {
              keys.removeAt(i);
              setState(() {});
              ref.read(macroRepositoryProvider).saveLayout(keys);
              ref.invalidate(keybarLayoutProvider);
            },
          ),
        ),
      ),
    );
  }

  Future<void> _addKey(List<String> keys) async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add key'),
        content: TextField(
            controller: ctrl,
            decoration:
                const InputDecoration(labelText: 'Key label or character')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Add')),
        ],
      ),
    );
    if (ok == true && ctrl.text.trim().isNotEmpty) {
      keys.add(ctrl.text.trim());
      setState(() {});
      await ref.read(macroRepositoryProvider).saveLayout(keys);
      ref.invalidate(keybarLayoutProvider);
    }
    ctrl.dispose();
  }
}
