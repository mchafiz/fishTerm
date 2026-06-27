import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'keychain_service.dart';
import 'biometric_service.dart';

final keychainServiceProvider = Provider<KeychainService>(
  (_) => KeychainServiceImpl(),
);

final biometricServiceProvider = Provider<BiometricService>(
  (_) => BiometricService(),
);
