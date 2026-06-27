import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/ssh_service.dart';
import '../credentials/credential_provider.dart';
import '../hosts/host.dart';
import 'session_state.dart';

// ponytail: hardcap 5 tabs MVP
const _maxTabs = 5;

final sshServiceProvider = Provider<SshService>((_) => SshService());

final activeTabIndexProvider = StateProvider<int>((_) => 0);

final sessionNotifierProvider =
    NotifierProvider<SessionNotifier, List<SessionState>>(SessionNotifier.new);

class SessionNotifier extends Notifier<List<SessionState>> {
  @override
  List<SessionState> build() => [];

  Future<SessionState?> openSession(Host host) async {
    if (state.length >= _maxTabs) return null;

    final credRepo = ref.read(credentialRepositoryProvider);
    final creds = await credRepo.getAll();
    final cred = creds.firstWhere((c) => c.id == host.credentialId);

    final sshService = ref.read(sshServiceProvider);
    final active = await sshService.connect(
      hostname: host.hostname,
      port: host.port,
      username: host.username,
      password: cred.password,
    );

    final session = SessionState(
      id: '${host.id}_${DateTime.now().millisecondsSinceEpoch}',
      tabName: host.alias,
      terminal: active.terminal,
      shell: active.shell,
      client: active.client,
    );

    state = [...state, session];
    ref.read(activeTabIndexProvider.notifier).state = state.length - 1;
    return session;
  }

  Future<void> closeSession(String id) async {
    final idx = state.indexWhere((s) => s.id == id);
    if (idx < 0) return;
    await state[idx].dispose();
    final newList = [...state]..removeAt(idx);
    state = newList;
    final tabIdx = ref.read(activeTabIndexProvider);
    if (tabIdx >= newList.length && newList.isNotEmpty) {
      ref.read(activeTabIndexProvider.notifier).state = newList.length - 1;
    }
  }
}
