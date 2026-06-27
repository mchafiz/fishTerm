import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'macro.dart';
import 'macro_provider.dart';
import 'smart_suggestion.dart';

String _resolveKey(String label) {
  switch (label) {
    case 'Esc':  return '\x1b';
    case 'Tab':  return '\t';
    case '↑':    return '\x1b[A';
    case '↓':    return '\x1b[B';
    case '←':    return '\x1b[D';
    case '→':    return '\x1b[C';
    default:     return label;
  }
}

class KeyboardBar extends ConsumerStatefulWidget {
  final void Function(String data) onKeyTap;
  const KeyboardBar({super.key, required this.onKeyTap});

  @override
  ConsumerState<KeyboardBar> createState() => _KeyboardBarState();
}

class _KeyboardBarState extends ConsumerState<KeyboardBar> {
  final _suggestion = SmartSuggestion();
  String? _pendingSuggestion;
  bool _ctrlActive = false;

  @override
  void initState() {
    super.initState();
    _suggestion.suggestions.listen((input) {
      if (mounted) setState(() => _pendingSuggestion = input);
    });
  }

  @override
  void dispose() {
    _suggestion.dispose();
    super.dispose();
  }

  void _handleKeyTap(String label) {
    HapticFeedback.lightImpact();
    if (label == 'Ctrl') {
      setState(() => _ctrlActive = !_ctrlActive);
      return;
    }
    if (label == 'Alt') {
      widget.onKeyTap('\x1b');
      return;
    }
    String data = _resolveKey(label);
    if (_ctrlActive && data.length == 1) {
      // Ctrl+char: subtract 64 from uppercase ASCII
      final char = data.toUpperCase();
      data = String.fromCharCode(char.codeUnitAt(0) - 64);
      setState(() => _ctrlActive = false);
    }
    widget.onKeyTap(data);
    _suggestion.track(data);
  }

  void _handleMacroTap(Macro macro) {
    HapticFeedback.lightImpact();
    widget.onKeyTap(macro.content);
    _suggestion.track(macro.content);
  }

  Future<void> _saveSuggestionAsMacro(String content) async {
    setState(() => _pendingSuggestion = null);
    final labelCtrl = TextEditingController(
        text: content.trim().split(' ').take(3).join(' '));
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Save as macro?'),
        content: TextField(
          controller: labelCtrl,
          decoration: const InputDecoration(labelText: 'Macro label'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Skip')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Save')),
        ],
      ),
    );
    if (ok == true && labelCtrl.text.trim().isNotEmpty) {
      await ref.read(macroRepositoryProvider).save(
            Macro.create(label: labelCtrl.text.trim(), content: content),
          );
      ref.invalidate(macrosProvider);
    }
    labelCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final layout = ref.watch(keybarLayoutProvider);
    final macros = ref.watch(macrosProvider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_pendingSuggestion != null)
          _SuggestionBanner(
            input: _pendingSuggestion!,
            onSave: () => _saveSuggestionAsMacro(_pendingSuggestion!),
            onDismiss: () => setState(() => _pendingSuggestion = null),
          ),
        Container(
          height: 44,
          color: const Color(0xFF21252B),
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              ...layout.when(
                loading: () => const [],
                error: (_, __) => const [],
                data: (keys) => keys
                    .map((k) => _KeyButton(
                          label: k,
                          isActive: k == 'Ctrl' && _ctrlActive,
                          onTap: () => _handleKeyTap(k),
                        ))
                    .toList(),
              ),
              ...macros.when(
                loading: () => const [],
                error: (_, __) => const [],
                data: (list) => list
                    .map((m) => _KeyButton(
                          label: m.label,
                          isMacro: true,
                          onTap: () => _handleMacroTap(m),
                        ))
                    .toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _KeyButton extends StatelessWidget {
  final String label;
  final bool isMacro;
  final bool isActive;
  final VoidCallback onTap;

  const _KeyButton({
    required this.label,
    this.isMacro = false,
    this.isActive = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: isActive
              ? const Color(0xFF61AFEF)
              : isMacro
                  ? const Color(0xFF3A3F4B)
                  : const Color(0xFF2C313A),
          borderRadius: BorderRadius.circular(4),
          border: isMacro
              ? Border.all(color: const Color(0xFF61AFEF), width: 0.5)
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.black : Colors.white,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

class _SuggestionBanner extends StatelessWidget {
  final String input;
  final VoidCallback onSave;
  final VoidCallback onDismiss;

  const _SuggestionBanner({
    required this.input,
    required this.onSave,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF2C313A),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          const Icon(Icons.bookmark_add, size: 14, color: Color(0xFF61AFEF)),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              'Save as macro: "${input.trim()}"',
              style: const TextStyle(
                  fontSize: 11, color: Color(0xFFABB2BF)),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          TextButton(
              onPressed: onSave,
              child: const Text('Yes', style: TextStyle(fontSize: 11))),
          TextButton(
              onPressed: onDismiss,
              child: const Text('No', style: TextStyle(fontSize: 11))),
        ],
      ),
    );
  }
}
