import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract class KeychainService {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class KeychainServiceImpl implements KeychainService {
  static const _opts = IOSOptions(
    accessibility: KeychainAccessibility.unlocked_this_device,
  );
  final _storage = const FlutterSecureStorage(iOptions: _opts);

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) => _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}
