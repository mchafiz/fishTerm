import 'dart:convert';
import 'package:uuid/uuid.dart';
import '../../core/keychain_service.dart';

class Macro {
  final String id;
  final String label;
  final String content;

  const Macro({required this.id, required this.label, required this.content});

  factory Macro.create({required String label, required String content}) =>
      Macro(id: const Uuid().v4(), label: label, content: content);

  factory Macro.fromJson(Map<String, dynamic> j) =>
      Macro(id: j['id'] as String, label: j['label'] as String, content: j['content'] as String);

  Map<String, dynamic> toJson() => {'id': id, 'label': label, 'content': content};

  Macro copyWith({String? label, String? content}) =>
      Macro(id: id, label: label ?? this.label, content: content ?? this.content);
}

const defaultKeybarKeys = [
  'Ctrl', 'Alt', 'Esc', 'Tab', '↑', '↓', '←', '→', '|', '`', '~',
];

class MacroRepository {
  static const _macroKey = 'fish_macros';
  static const _layoutKey = 'fish_keybar_layout';
  final KeychainService _keychain;

  MacroRepository(this._keychain);

  Future<List<Macro>> getAll() async {
    final raw = await _keychain.read(_macroKey);
    if (raw == null) return [];
    return (jsonDecode(raw) as List)
        .map((e) => Macro.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> save(Macro m) async {
    final list = await getAll();
    final idx = list.indexWhere((e) => e.id == m.id);
    if (idx >= 0) { list[idx] = m; } else { list.add(m); }
    await _keychain.write(_macroKey, jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  Future<void> delete(String id) async {
    final list = await getAll();
    list.removeWhere((e) => e.id == id);
    await _keychain.write(_macroKey, jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  Future<List<String>> getLayout() async {
    final raw = await _keychain.read(_layoutKey);
    if (raw == null) return defaultKeybarKeys;
    return (jsonDecode(raw) as List).cast<String>();
  }

  Future<void> saveLayout(List<String> keys) async {
    await _keychain.write(_layoutKey, jsonEncode(keys));
  }
}
