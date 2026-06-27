import 'dart:convert';
import 'package:uuid/uuid.dart';
import '../../core/keychain_service.dart';

class Host {
  final String id;
  final String alias;
  final String hostname;
  final int port;
  final String username;
  final String credentialId;

  const Host({
    required this.id,
    required this.alias,
    required this.hostname,
    required this.port,
    required this.username,
    required this.credentialId,
  });

  factory Host.create({
    required String alias,
    required String hostname,
    required int port,
    required String username,
    required String credentialId,
  }) =>
      Host(
        id: const Uuid().v4(),
        alias: alias,
        hostname: hostname,
        port: port,
        username: username,
        credentialId: credentialId,
      );

  factory Host.fromJson(Map<String, dynamic> j) => Host(
        id: j['id'] as String,
        alias: j['alias'] as String,
        hostname: j['hostname'] as String,
        port: j['port'] as int,
        username: j['username'] as String,
        credentialId: j['credentialId'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'alias': alias,
        'hostname': hostname,
        'port': port,
        'username': username,
        'credentialId': credentialId,
      };

  Host copyWith({
    String? alias,
    String? hostname,
    int? port,
    String? username,
    String? credentialId,
  }) =>
      Host(
        id: id,
        alias: alias ?? this.alias,
        hostname: hostname ?? this.hostname,
        port: port ?? this.port,
        username: username ?? this.username,
        credentialId: credentialId ?? this.credentialId,
      );

  @override
  bool operator ==(Object other) =>
      other is Host &&
      other.id == id &&
      other.alias == alias &&
      other.hostname == hostname &&
      other.port == port &&
      other.username == username &&
      other.credentialId == credentialId;

  @override
  int get hashCode => Object.hash(id, alias, hostname, port, username, credentialId);
}

class HostRepository {
  static const _key = 'fish_hosts';
  final KeychainService _keychain;

  HostRepository(this._keychain);

  Future<List<Host>> getAll() async {
    final raw = await _keychain.read(_key);
    if (raw == null) return [];
    return (jsonDecode(raw) as List)
        .map((e) => Host.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> save(Host h) async {
    final list = await getAll();
    final idx = list.indexWhere((e) => e.id == h.id);
    if (idx >= 0) { list[idx] = h; } else { list.add(h); }
    await _keychain.write(_key, jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  Future<void> delete(String id) async {
    final list = await getAll();
    list.removeWhere((e) => e.id == id);
    await _keychain.write(_key, jsonEncode(list.map((e) => e.toJson()).toList()));
  }
}
