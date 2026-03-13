import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/home/screens/parent_home_screen.dart';
import '../../features/home/screens/nurse_home_screen.dart';
import '../../shared/models/app_user.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = _AuthChangeNotifier(ref);

  return GoRouter(
    initialLocation: '/login',
    refreshListenable: notifier,
    redirect: (context, state) {
      final authState = ref.read(firebaseAuthProvider);
      final isLoggedIn = authState.valueOrNull != null;
      final isLoginRoute = state.matchedLocation == '/login';

      if (!isLoggedIn) return isLoginRoute ? null : '/login';

      if (isLoginRoute) {
        final user = ref.read(appUserProvider).valueOrNull;
        if (user == null) return null;
        return _homeRouteForRole(user.role);
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/home/parent',
        builder: (_, __) => const ParentHomeScreen(),
      ),
      GoRoute(
        path: '/home/nurse',
        builder: (_, __) => const NurseHomeScreen(),
      ),
    ],
  );
});

String _homeRouteForRole(UserRole role) {
  return switch (role) {
    UserRole.parent => '/home/parent',
    UserRole.nurse => '/home/nurse',
    UserRole.doctor => '/home/parent', // fase 2: ruta propia
  };
}

class _AuthChangeNotifier extends ChangeNotifier {
  _AuthChangeNotifier(Ref ref) {
    ref.listen(firebaseAuthProvider, (_, __) => notifyListeners());
    ref.listen(appUserProvider, (_, __) => notifyListeners());
  }
}
