import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod/riverpod.dart';

import 'package:velvet/core/widgets/main_shell_page.dart';
import 'package:velvet/features/booking/presentation/bloc/booking_bloc.dart';
import 'package:velvet/features/onboarding/presentation/pages/splash_page.dart';
import 'package:velvet/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:velvet/features/onboarding/presentation/pages/login_page.dart';
import 'package:velvet/features/onboarding/presentation/pages/register_page.dart';
import 'package:velvet/features/search/domain/entities/train_search.dart';
import 'package:velvet/features/search/presentation/pages/home_page.dart';
import 'package:velvet/features/search/presentation/pages/search_results_page.dart';
import 'package:velvet/features/booking/presentation/pages/seat_selection_page.dart';
import 'package:velvet/features/booking/presentation/pages/booking_summary_page.dart';
import 'package:velvet/features/booking/presentation/pages/payment_page.dart';
import 'package:velvet/features/booking/presentation/pages/confirmation_page.dart';
import 'package:velvet/features/trips/presentation/pages/trips_page.dart';
import 'package:velvet/features/trips/presentation/pages/trip_detail_page.dart';
import 'package:velvet/features/journey/presentation/pages/journey_page.dart';
import 'package:velvet/features/notifications/presentation/pages/notifications_page.dart';
import 'package:velvet/features/profile/presentation/pages/profile_page.dart';

// ── Navigator keys ────────────────────────────────────────────────────────────

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final _shellHomeKey = GlobalKey<NavigatorState>(debugLabel: 'shell-home');
final _shellTripsKey = GlobalKey<NavigatorState>(debugLabel: 'shell-trips');
final _shellJourneyKey = GlobalKey<NavigatorState>(debugLabel: 'shell-journey');
final _shellProfileKey = GlobalKey<NavigatorState>(debugLabel: 'shell-profile');

// ── Router provider ───────────────────────────────────────────────────────────

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    debugLogDiagnostics: false,
    routes: [
      // ── Splash ──────────────────────────────────────────────────────────────
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashPage(),
      ),

      // ── Notifications ────────────────────────────────────────────────────
      GoRoute(
        path: '/notifications',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const NotificationsPage(),
      ),

      // ── Onboarding ──────────────────────────────────────────────────────────
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),

      // ── Main shell with bottom navigation ────────────────────────────────
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => MainShellPage(
          navigationShell: navigationShell,
        ),
        branches: [
          // Tab 0 — Accueil
          StatefulShellBranch(
            navigatorKey: _shellHomeKey,
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),

          // Tab 1 — Voyages
          StatefulShellBranch(
            navigatorKey: _shellTripsKey,
            routes: [
              GoRoute(
                path: '/trips',
                builder: (context, state) => const TripsPage(),
              ),
            ],
          ),

          // Tab 2 — En route
          StatefulShellBranch(
            navigatorKey: _shellJourneyKey,
            routes: [
              GoRoute(
                path: '/journey',
                builder: (context, state) => const JourneyPage(),
              ),
            ],
          ),

          // Tab 3 — Profil
          StatefulShellBranch(
            navigatorKey: _shellProfileKey,
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),

      // ── Search results ───────────────────────────────────────────────────
      GoRoute(
        path: '/search-results',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => SearchResultsPage(
          query: state.extra as SearchQuery?,
        ),
      ),

      // ── Booking funnel ───────────────────────────────────────────────────
      // All booking pages share a single BookingBloc instance via ShellRoute.
      ShellRoute(
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state, child) => BlocProvider(
          create: (_) => BookingBloc(),
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/booking/seat-selection',
            builder: (context, state) {
              final trainId =
                  state.uri.queryParameters['trainId'] ?? 'tgv-8543';
              return SeatSelectionPage(trainId: trainId);
            },
          ),
          GoRoute(
            path: '/booking/summary',
            builder: (context, state) => const BookingSummaryPage(),
          ),
          GoRoute(
            path: '/booking/payment',
            builder: (context, state) => const PaymentPage(),
          ),
          GoRoute(
            path: '/booking/confirmation',
            builder: (context, state) => const ConfirmationPage(),
          ),
        ],
      ),

      // ── Trip detail ──────────────────────────────────────────────────────
      GoRoute(
        path: '/trip/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final tripId = state.pathParameters['id'] ?? '';
          return TripDetailPage(tripId: tripId);
        },
      ),
    ],

    // ── Error page ─────────────────────────────────────────────────────────
    errorBuilder: (context, state) => _ErrorPage(error: state.error),
  );
});

// ── Fallback error page ───────────────────────────────────────────────────────

class _ErrorPage extends StatelessWidget {
  const _ErrorPage({this.error});

  final Exception? error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Page introuvable',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if (error != null) ...[
              const SizedBox(height: 8),
              Text(
                error.toString(),
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 24),
            TextButton(
              onPressed: () => context.go('/'),
              child: const Text('Retour à l\'accueil'),
            ),
          ],
        ),
      ),
    );
  }
}
