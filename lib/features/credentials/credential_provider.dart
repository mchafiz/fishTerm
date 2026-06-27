import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers.dart';
import 'credential.dart';

final credentialRepositoryProvider = Provider<CredentialRepository>(
  (ref) => CredentialRepository(ref.read(keychainServiceProvider)),
);

final credentialsProvider = FutureProvider<List<Credential>>(
  (ref) => ref.read(credentialRepositoryProvider).getAll(),
);
