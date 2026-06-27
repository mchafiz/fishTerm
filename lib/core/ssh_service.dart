import 'dart:convert';
import 'dart:typed_data';
import 'package:dartssh2/dartssh2.dart';
import 'package:xterm/xterm.dart';

class ActiveSession {
  final SSHClient client;
  final SSHSession shell;
  final Terminal terminal;

  const ActiveSession({
    required this.client,
    required this.shell,
    required this.terminal,
  });

  Future<void> dispose() async {
    shell.close();
    client.close();
  }
}

class SshService {
  Future<ActiveSession> connect({
    required String hostname,
    required int port,
    required String username,
    required String password,
    int termWidth = 80,
    int termHeight = 24,
  }) async {
    final socket = await SSHSocket.connect(hostname, port);
    final client = SSHClient(
      socket,
      username: username,
      onPasswordRequest: () => password,
    );
    await client.authenticated;

    final terminal = Terminal(maxLines: 1000);

    final shell = await client.shell(
      pty: SSHPtyConfig(
        type: 'xterm-256color',
        width: termWidth,
        height: termHeight,
      ),
    );

    // SSH stdout/stderr → terminal display
    shell.stdout
        .listen((data) => terminal.write(utf8.decode(data, allowMalformed: true)));
    shell.stderr
        .listen((data) => terminal.write(utf8.decode(data, allowMalformed: true)));

    // terminal keystrokes → SSH stdin
    terminal.onOutput =
        (data) => shell.stdin.add(Uint8List.fromList(utf8.encode(data)));

    // terminal resize → SSH PTY resize
    terminal.onResize = (w, h, pw, ph) => shell.resizeTerminal(w, h);

    return ActiveSession(client: client, shell: shell, terminal: terminal);
  }
}
