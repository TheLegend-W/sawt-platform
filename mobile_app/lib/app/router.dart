import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/register_screen.dart';
import '../features/discovery/presentation/discovery_screen.dart';
import '../features/discovery/presentation/track_detail_screen.dart';
import '../features/notifications/presentation/notifications_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/singer/singer_profile_screen.dart';
import '../features/splash/splash_screen.dart';

class AppRoutes {
  const AppRoutes._();

  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const home = '/home';
  static const notifications = '/notifications';

  static String trackPath(String id) => '/track/$id';
  static String singerPath(String userId) => '/singer/$userId';
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, __) => const SplashScreen()),
      GoRoute(path: AppRoutes.onboarding, builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: AppRoutes.login, builder: (_, __) => const LoginScreen()),
      GoRoute(path: AppRoutes.register, builder: (_, __) => const RegisterScreen()),
      GoRoute(path: AppRoutes.home, builder: (_, __) => const DiscoveryScreen()),
      GoRoute(path: AppRoutes.notifications, builder: (_, __) => const NotificationsScreen()),
      GoRoute(
        path: '/track/:id',
        builder: (_, state) => TrackDetailScreen(trackId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/singer/:id',
        builder: (_, state) => SingerProfileScreen(singerId: state.pathParameters['id']!),
      ),
    ],
  );
});
