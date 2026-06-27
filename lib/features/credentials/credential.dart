import 'dart:convert';
import 'package:uuid/uuid.dart';
import '../../core/keychain_service.dart';

class Credential {
  final String id;
  final String label;
  final String username;
  final String password;

  const Credential({
    required this.id,
    required this.label,
    required this.username,
    required this.password,
  });

  factory Credential.create({
    required String label,
    required String username,
    required String password,
  }) =>
      Credential(id: const Uuid().v4(), label: label, username: username, password: password);

  factory Credential.fromJson(Map<String, dynamic> j) => Credential(
        id: j['id'] as String,
        label: j['label'] as String,
        username: j['username'] as String,
        password: j['password'] as String,
      );

  Map<String, dynamic> toJson() =>
      {'id': id, 'label': label, 'username': username, 'password': password};

  Credential copyWith({String? label, String? username, String? password}) => Credential(
        id: id,
        label: label ?? this.label,
        username: username ?? this.username,
        password: password ?? this.password,
      );

  @override
  bool operator ==(Object other) =>
      other is Credential &&
      other.id == id &&
      other.label == label &&
      other.username == username &&
      other.password == password;

  @override
  int get hashCode => Object.hash(id, label, username, password);
}

class CredentialRepository {
  static const _key = 'fish_credentials';
  final KeychainService _keychain;

  CredentialRepository(this._keychain);

  Future<List<Credential>> getAll() async {
    final raw = await _keychain.read(_key);
    if (raw == null) return [];
    return (jsonDecode(raw) as List)
        .map((e) => Credential.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> save(Credential c) async {
    final list = await getAll();
    final idx = list.indexWhere((e) => e.id == c.id);
    if (idx >= 0) { list[idx] = c; } else { list.add(c); }
    await _keychain.write(_key, jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  Future<void> delete(String id) async {
    final list = await getAll();
    list.removeWhere((e) => e.id == id);
    await _keychain.write(_key, jsonEncode(list.map((e) => e.toJson()).toList()));
  }
}
