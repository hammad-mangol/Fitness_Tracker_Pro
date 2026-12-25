import 'package:go_router/go_router.dart';
import '../../features/shell/app_shell.dart';
import '../../features/auth/auth_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const AppShell()),
    GoRoute(path: '/auth', builder: (context, state) => const AuthScreen()),
  ],
);
