import 'package:flutter_test/flutter_test.dart';
import 'package:fishterm/core/keychain_service.dart';
import 'package:fishterm/features/hosts/host.dart';

class _MockKeychain implements KeychainService {
  final _store = <String, String>{};
  @override Future<String?> read(String key) async => _store[key];
  @override Future<void> write(String key, String value) async => _store[key] = value;
  @override Future<void> delete(String key) async => _store.remove(key);
}

void main() {
  group('Host', () {
    test('round-trips through JSON', () {
      const h = Host(id: '1', alias: 'prod', hostname: '10.0.0.1', port: 22,
          username: 'root', credentialId: 'c1');
      expect(Host.fromJson(h.toJson()), equals(h));
    });
  });

  group('HostRepository', () {
    late HostRepository repo;
    setUp(() => repo = HostRepository(_MockKeychain()));

    test('getAll returns empty list initially', () async {
      expect(await repo.getAll(), isEmpty);
    });

    test('save and retrieve host', () async {
      const h = Host(id: '1', alias: 'prod', hostname: '10.0.0.1', port: 22,
          username: 'root', credentialId: 'c1');
      await repo.save(h);
      expect(await repo.getAll(), [h]);
    });

    test('save updates existing host', () async {
      const h = Host(id: '1', alias: 'prod', hostname: '10.0.0.1', port: 22,
          username: 'root', credentialId: 'c1');
      await repo.save(h);
      await repo.save(h.copyWith(alias: 'prod-updated'));
      final all = await repo.getAll();
      expect(all.length, 1);
      expect(all.first.alias, 'prod-updated');
    });

    test('delete removes host', () async {
      const h = Host(id: '1', alias: 'prod', hostname: '10.0.0.1', port: 22,
          username: 'root', credentialId: 'c1');
      await repo.save(h);
      await repo.delete('1');
      expect(await repo.getAll(), isEmpty);
    });
  });
}
