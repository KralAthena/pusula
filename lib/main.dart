import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/network/dio_client.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/main/main_layout.dart';

void main() {
  runApp(const ProviderScope(child: PusulaApp()));
}

/// Ensures token-refresh logout callback is set when Dio is first used.
final _tokenRefreshInitProvider = Provider<void>((ref) {
  ref.watch(dioProvider);
  setTokenRefreshLogoutCallback(() => ref.read(authProvider.notifier).logout());
});

final goRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final isAuth = authState.isAuthenticated;
      final goingToLogin = state.fullPath == '/login';

      if (!isAuth && !goingToLogin) {
        return '/login';
      }

      if (isAuth && goingToLogin) {
        return '/';
      }

      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/', builder: (context, state) => const MainLayout()),
    ],
  );
});

class PusulaApp extends ConsumerStatefulWidget {
  const PusulaApp({super.key});

  @override
  ConsumerState<PusulaApp> createState() => _PusulaAppState();
}

class _PusulaAppState extends ConsumerState<PusulaApp> {
  @override
  void initState() {
    super.initState();
    // Check initial auth state so it bypasses login if already authenticated
    Future.microtask(() {
      ref.read(authProvider.notifier).checkInitialState();
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(_tokenRefreshInitProvider);
    final router = ref.watch(goRouterProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'Pusula',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
