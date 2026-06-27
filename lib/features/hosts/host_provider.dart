import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers.dart';
import 'host.dart';

final hostRepositoryProvider = Provider<HostRepository>(
  (ref) => HostRepository(ref.read(keychainServiceProvider)),
);

final hostsProvider = FutureProvider<List<Host>>(
  (ref) => ref.read(hostRepositoryProvider).getAll(),
);
