import 'package:go_router/go_router.dart';
import 'providers/bloom_provider.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/onboarding/pick_rituals_screen.dart';
import 'screens/onboarding/welcome_screen.dart';
import 'screens/home/home_dashboard_screen.dart';
import 'screens/ritual/ritual_details_screen.dart';
import 'screens/ritual/active_ritual_screen.dart';
import 'screens/ritual/ritual_session_screen.dart';
import 'screens/ritual/ritual_statistics_screen.dart';
import 'screens/ritual/ritual_history_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/ritual/my_rituals_screen.dart';

GoRouter createRouter({
  required String initialLocation,
  required BloomProvider provider,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    // ✅ FIX: HAPUS refreshListenable: provider
    // karena bikin rebuild router tiap notifyListeners (flicker/glitch)
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/pick-rituals',
        builder: (context, state) => const PickRitualsScreen(),
      ),
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeDashboardScreen(),
      ),
      GoRoute(
        path: '/ritual/:id',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '1';
          return RitualDetailsScreen(ritualId: id);
        },
      ),
      GoRoute(
        path: '/ritual-session/:id',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '5';
          return RitualSessionScreen(ritualId: id);
        },
      ),
      GoRoute(
        path: '/active-ritual/:id',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '3';
          return ActiveRitualScreen(ritualId: id);
        },
      ),
      GoRoute(
        path: '/statistics',
        builder: (context, state) => const RitualStatisticsScreen(),
      ),
      GoRoute(
        path: '/history',
        builder: (context, state) => const RitualHistoryScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/my-rituals',
        builder: (context, state) => const MyRitualsScreen(),
      ),
    ],
  );
}
