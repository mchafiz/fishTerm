import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as enc;
import 'package:path_provider/path_provider.dart';
import '../features/credentials/credential.dart';
import '../features/hosts/host.dart';
import '../features/keyboard/macro.dart';
import 'keychain_service.dart';

class ExportService {
  final KeychainService _keychain;

  ExportService(this._keychain);

  // Derive AES-256 key from password via SHA-256
  enc.Key _keyFromPassword(String password) =>
      enc.Key(Uint8List.fromList(sha256.convert(utf8.encode(password)).bytes));

  Future<File> exportToFile(String password) async {
    final hosts = await HostRepository(_keychain).getAll();
    final creds = await CredentialRepository(_keychain).getAll();
    final macros = await MacroRepository(_keychain).getAll();
    final layout = await MacroRepository(_keychain).getLayout();

    final payload = jsonEncode({
      'version': 1,
      'hosts': hosts.map((h) => h.toJson()).toList(),
      'credentials': creds.map((c) => c.toJson()).toList(),
      'macros': macros.map((m) => m.toJson()).toList(),
      'keybarLayout': layout,
    });

    final key = _keyFromPassword(password);
    final iv = enc.IV.fromSecureRandom(16);
    final encrypter = enc.Encrypter(enc.AES(key));
    final encrypted = encrypter.encrypt(payload, iv: iv);

    // File format: 16 bytes IV + encrypted bytes
    final bytes = Uint8List(16 + encrypted.bytes.length);
    bytes.setRange(0, 16, iv.bytes);
    bytes.setRange(16, bytes.length, encrypted.bytes);

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/fishterm_backup.fish');
    await file.writeAsBytes(bytes);
    return file;
  }

  Future<void> importFromFile(String path, String password) async {
    final bytes = await File(path).readAsBytes();
    if (bytes.length < 17) throw const FormatException('Invalid backup file');

    final iv = enc.IV(bytes.sublist(0, 16));
    final encryptedBytes = bytes.sublist(16);

    final key = _keyFromPassword(password);
    final encrypter = enc.Encrypter(enc.AES(key));

    final String payload;
    try {
      payload = encrypter.decrypt(enc.Encrypted(encryptedBytes), iv: iv);
    } catch (_) {
      throw Exception('Wrong password or corrupted file');
    }

    final data = jsonDecode(payload) as Map<String, dynamic>;
    if ((data['version'] as int?) != 1) {
      throw const FormatException('Unsupported backup version');
    }

    final hostRepo = HostRepository(_keychain);
    final credRepo = CredentialRepository(_keychain);
    final macroRepo = MacroRepository(_keychain);

    for (final h in (data['hosts'] as List)) {
      await hostRepo.save(Host.fromJson(h as Map<String, dynamic>));
    }
    for (final c in (data['credentials'] as List)) {
      await credRepo.save(Credential.fromJson(c as Map<String, dynamic>));
    }
    for (final m in (data['macros'] as List)) {
      await macroRepo.save(Macro.fromJson(m as Map<String, dynamic>));
    }
    final layout = (data['keybarLayout'] as List).cast<String>();
    await macroRepo.saveLayout(layout);
  }
}
