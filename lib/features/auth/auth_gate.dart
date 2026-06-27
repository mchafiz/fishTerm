import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers.dart';

// ponytail: re-auth after 30s background via AppLifecycleListener
class AuthGate extends ConsumerStatefulWidget {
  final Widget child;
  const AuthGate({super.key, required this.child});

  @override
  ConsumerState<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends ConsumerState<AuthGate> {
  bool _authenticated = false;
  DateTime? _backgroundedAt;
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onHide: () => _backgroundedAt = DateTime.now(),
      onShow: () {
        final bg = _backgroundedAt;
        if (bg != null && DateTime.now().difference(bg).inSeconds > 30) {
          setState(() => _authenticated = false);
          _authenticate();
        }
      },
    );
    _authenticate();
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  Future<void> _authenticate() async {
    final bio = ref.read(biometricServiceProvider);
    final ok = await bio.authenticate();
    if (mounted) setState(() => _authenticated = ok);
  }

  @override
  Widget build(BuildContext context) {
    if (_authenticated) return widget.child;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('fishTerm',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              icon: const Icon(Icons.fingerprint),
              label: const Text('Authenticate'),
              onPressed: _authenticate,
            ),
          ],
        ),
      ),
    );
  }
}
