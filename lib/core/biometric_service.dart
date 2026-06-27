import 'package:local_auth/local_auth.dart';

class BiometricService {
  final _auth = LocalAuthentication();

  Future<bool> isAvailable() => _auth.canCheckBiometrics;

  Future<bool> authenticate() => _auth.authenticate(
        localizedReason: 'Authenticate to open fishTerm',
        options: const AuthenticationOptions(biometricOnly: false),
      );
}
