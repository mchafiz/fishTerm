import 'package:dartssh2/dartssh2.dart';
import 'package:xterm/xterm.dart';

class SessionState {
  final String id;
  final String tabName;
  final Terminal terminal;
  final SSHSession shell;
  final SSHClient client;

  const SessionState({
    required this.id,
    required this.tabName,
    required this.terminal,
    required this.shell,
    required this.client,
  });

  Future<void> dispose() async {
    shell.close();
    client.close();
  }
}
