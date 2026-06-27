import 'package:flutter_test/flutter_test.dart';
import 'package:fishterm/core/keychain_service.dart';
import 'package:fishterm/features/credentials/credential.dart';

class _MockKeychain implements KeychainService {
  final _store = <String, String>{};
  @override Future<String?> read(String key) async => _store[key];
  @override Future<void> write(String key, String value) async => _store[key] = value;
  @override Future<void> delete(String key) async => _store.remove(key);
}

void main() {
  group('Credential', () {
    test('round-trips through JSON', () {
      const c = Credential(id: '1', label: 'prod', username: 'root', password: 'secret');
      expect(Credential.fromJson(c.toJson()), equals(c));
    });

    test('copyWith changes only specified fields', () {
      const c = Credential(id: '1', label: 'prod', username: 'root', password: 'secret');
      final c2 = c.copyWith(label: 'staging');
      expect(c2.id, '1');
      expect(c2.label, 'staging');
      expect(c2.password, 'secret');
    });
  });

  group('CredentialRepository', () {
    late CredentialRepository repo;
    setUp(() => repo = CredentialRepository(_MockKeychain()));

    test('getAll returns empty list when nothing saved', () async {
      expect(await repo.getAll(), isEmpty);
    });

    test('save then getAll returns saved credential', () async {
      const c = Credential(id: '1', label: 'prod', username: 'root', password: 'secret');
      await repo.save(c);
      expect(await repo.getAll(), [c]);
    });

    test('save overwrites existing id', () async {
      const c = Credential(id: '1', label: 'prod', username: 'root', password: 'secret');
      await repo.save(c);
      await repo.save(c.copyWith(label: 'updated'));
      final all = await repo.getAll();
      expect(all.length, 1);
      expect(all.first.label, 'updated');
    });

    test('delete removes credential', () async {
      const c = Credential(id: '1', label: 'prod', username: 'root', password: 'secret');
      await repo.save(c);
      await repo.delete('1');
      expect(await repo.getAll(), isEmpty);
    });
  });
}
