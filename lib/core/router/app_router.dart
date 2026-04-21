import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../screens/splash/splash_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/trip_planner/trip_planner_screen.dart';
import '../../screens/trip_planner/trip_detail_screen.dart';
import '../../screens/journal/journal_screen.dart';
import '../../screens/journal/journal_entry_screen.dart';
import '../../screens/profile/profile_screen.dart';

class AppRouter {
  static GoRouter createRouter(BuildContext context) {
    return GoRouter(
      initialLocation: '/',
      redirect: (context, state) {
        final authProvider = Provider.of<AuthProvider>(
          context,
          listen: false,
        );

        final isAuthenticated = authProvider.isAuthenticated;
        final location = state.matchedLocation;

        final isAuthRoute =
            location == '/login' || location == '/register';
        final isSplash = location == '/';

        // Always allow splash
        if (isSplash) return null;

        // Not authenticated → go to login
        if (!isAuthenticated && !isAuthRoute) return '/login';

        // Already authenticated → go to home
        if (isAuthenticated && isAuthRoute) return '/home';

        return null;
      },
      routes: [
        // Splash
        GoRoute(
          path: '/',
          builder: (context, state) => const SplashScreen(),
        ),

        // Login
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),

        // Register
        GoRoute(
          path: '/register',
          builder: (context, state) => const RegisterScreen(),
        ),

        // Shell with bottom nav
        ShellRoute(
          builder: (context, state, child) {
            return HomeScreen(child: child);
          },
          routes: [
            // Home
            GoRoute(
              path: '/home',
              builder: (context, state) => const HomeContent(),
            ),

            // Trips
            GoRoute(
              path: '/trips',
              builder: (context, state) =>
                  const TripPlannerScreen(),
              routes: [
                GoRoute(
                  path: ':tripId',
                  builder: (context, state) {
                    final tripId =
                        state.pathParameters['tripId'] ?? '';
                    return TripDetailScreen(tripId: tripId);
                  },
                ),
              ],
            ),

            // Journal
            GoRoute(
              path: '/journal',
              builder: (context, state) => const JournalScreen(),
              routes: [
                GoRoute(
                  path: 'entry',
                  builder: (context, state) {
                    final tripId =
                        state.uri.queryParameters['tripId'];
                    return JournalEntryScreen(tripId: tripId);
                  },
                ),
              ],
            ),

            // Profile
            GoRoute(
              path: '/profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],

      // Error page
      errorBuilder: (context, state) => Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 64,
                color: Colors.red,
              ),
              const SizedBox(height: 16),
              Text(
                'Page not found',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => context.go('/'),
                child: const Text('Go Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}