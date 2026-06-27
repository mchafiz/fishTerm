import 'package:flutter_test/flutter_test.dart';
import 'package:fishterm/core/keychain_service.dart';

class _MockKeychain implements KeychainService {
  final _store = <String, String>{};
  @override Future<String?> read(String key) async => _store[key];
  @override Future<void> write(String key, String value) async => _store[key] = value;
  @override Future<void> delete(String key) async => _store.remove(key);
}

void main() {
  group('KeychainService interface', () {
    late KeychainService svc;
    setUp(() => svc = _MockKeychain());

    test('write then read returns value', () async {
      await svc.write('k', 'v');
      expect(await svc.read('k'), 'v');
    });

    test('read missing key returns null', () async {
      expect(await svc.read('missing'), isNull);
    });

    test('delete removes value', () async {
      await svc.write('k', 'v');
      await svc.delete('k');
      expect(await svc.read('k'), isNull);
    });
  });
}
