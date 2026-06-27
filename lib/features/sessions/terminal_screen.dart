import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xterm/xterm.dart';
import '../hosts/host.dart';
import '../keyboard/keyboard_bar.dart';
import 'session_provider.dart';
import 'session_state.dart';

class TerminalScreen extends ConsumerStatefulWidget {
  final Host? connectHost;
  const TerminalScreen({super.key, this.connectHost});

  @override
  ConsumerState<TerminalScreen> createState() => _TerminalScreenState();
}

class _TerminalScreenState extends ConsumerState<TerminalScreen> {
  bool _connecting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.connectHost != null) {
      _openSession(widget.connectHost!);
    }
  }

  Future<void> _openSession(Host host) async {
    setState(() { _connecting = true; _error = null; });
    try {
      await ref.read(sessionNotifierProvider.notifier).openSession(host);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _connecting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sessions = ref.watch(sessionNotifierProvider);
    final activeIdx = ref.watch(activeTabIndexProvider);

    if (_connecting) {
      return const Scaffold(
        body: Center(child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Connecting...'),
          ],
        )),
      );
    }

    if (_error != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error, color: Colors.red, size: 48),
              const SizedBox(height: 16),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Back'),
              ),
            ],
          ),
        ),
      );
    }

    if (sessions.isEmpty) {
      return const Scaffold(body: Center(child: Text('No active sessions')));
    }

    final current = sessions[activeIdx.clamp(0, sessions.length - 1)];

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            _TabBar(sessions: sessions, activeIdx: activeIdx, ref: ref),
            Expanded(child: _TerminalView(session: current)),
            KeyboardBar(onKeyTap: (key) => current.terminal.textInput(key)),
          ],
        ),
      ),
    );
  }
}

class _TabBar extends StatelessWidget {
  final List<SessionState> sessions;
  final int activeIdx;
  final WidgetRef ref;

  const _TabBar(
      {required this.sessions, required this.activeIdx, required this.ref});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      color: const Color(0xFF21252B),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: sessions.length,
        itemBuilder: (ctx, i) {
          final isActive = i == activeIdx;
          return GestureDetector(
            onTap: () =>
                ref.read(activeTabIndexProvider.notifier).state = i,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: isActive ? Colors.black : const Color(0xFF21252B),
                border: Border(
                  bottom: BorderSide(
                    color: isActive
                        ? const Color(0xFF61AFEF)
                        : Colors.transparent,
                    width: 2,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Text(
                    sessions[i].tabName,
                    style: TextStyle(
                      color: isActive ? Colors.white : Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: () => ref
                        .read(sessionNotifierProvider.notifier)
                        .closeSession(sessions[i].id),
                    child:
                        const Icon(Icons.close, size: 14, color: Colors.grey),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TerminalView extends StatelessWidget {
  final SessionState session;
  const _TerminalView({required this.session});

  @override
  Widget build(BuildContext context) {
    return TerminalView(
      session.terminal,
      theme: const TerminalTheme(
        cursor: Color(0xFFABB2BF),
        selection: Color(0x44FFFFFF),
        foreground: Color(0xFFABB2BF),
        background: Colors.black,
        black: Color(0xFF1E2127),
        red: Color(0xFFE06C75),
        green: Color(0xFF98C379),
        yellow: Color(0xFFE5C07B),
        blue: Color(0xFF61AFEF),
        magenta: Color(0xFFC678DD),
        cyan: Color(0xFF56B6C2),
        white: Color(0xFFABB2BF),
        brightBlack: Color(0xFF3E4451),
        brightRed: Color(0xFFE06C75),
        brightGreen: Color(0xFF98C379),
        brightYellow: Color(0xFFE5C07B),
        brightBlue: Color(0xFF61AFEF),
        brightMagenta: Color(0xFFC678DD),
        brightCyan: Color(0xFF56B6C2),
        brightWhite: Color(0xFFFFFFFF),
        searchHitBackground: Color(0xFFFFFF2B),
        searchHitBackgroundCurrent: Color(0xFF31FF26),
        searchHitForeground: Color(0xFF000000),
      ),
      textStyle: const TerminalStyle(
        fontSize: 14,
        fontFamily: 'JetBrainsMono',
      ),
      autofocus: true,
    );
  }
}
