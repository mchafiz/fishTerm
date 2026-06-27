import 'package:go_router/go_router.dart';
import '../features/auth/auth_gate.dart';
import '../features/credentials/credential_list_screen.dart';
import '../features/hosts/host.dart';
import '../features/hosts/host_list_screen.dart';
import '../features/sessions/terminal_screen.dart';
import '../features/settings/keyboard_layout_screen.dart';
import '../features/settings/macros_screen.dart';
import '../features/settings/import_export_screen.dart';
import '../features/settings/settings_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/auth',
  routes: [
    GoRoute(
      path: '/auth',
      builder: (_, __) => const AuthGate(child: HostListScreen()),
    ),
    GoRoute(
      path: '/hosts',
      builder: (_, __) => const HostListScreen(),
    ),
    GoRoute(
      path: '/terminal',
      builder: (_, state) {
        // extra is the Host to connect to (passed from HostListScreen)
        // If extra is null, we already have sessions open — show terminal
        return TerminalScreen(connectHost: state.extra as Host?);
      },
    ),
    GoRoute(
      path: '/settings',
      builder: (_, __) => const SettingsScreen(),
      routes: [
        GoRoute(
          path: 'credentials',
          builder: (_, __) => const CredentialListScreen(),
        ),
        GoRoute(
          path: 'macros',
          builder: (_, __) => const MacrosScreen(),
        ),
        GoRoute(
          path: 'keyboard-layout',
          builder: (_, __) => const KeyboardLayoutScreen(),
        ),
        GoRoute(
          path: 'import-export',
          builder: (_, __) => const ImportExportScreen(),
        ),
      ],
    ),
  ],
);
