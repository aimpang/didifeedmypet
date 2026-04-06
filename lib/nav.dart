import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'screens/home_screen.dart';
import 'screens/history_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/paywall_screen.dart';
import 'screens/legal_screen.dart';
import 'screens/onboarding/welcome_screen.dart';
import 'screens/onboarding/pet_setup_screen.dart';
import 'screens/onboarding/schedule_screen.dart';
import 'services/storage_service.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

final GoRouter router = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/splash',
  redirect: (context, state) {
    // Only check if it's initialized. Actual redirect logic happens
    // after initialization. Wait for Splash if not loaded.
    final storage = context.read<StorageService>();
    if (!storage.initialized) {
      return '/splash';
    }

    final isSplash = state.matchedLocation == '/splash';
    final hasOnboarded = storage.hasCompletedOnboarding;

    // Premium gate: adding/managing additional pets is a Premium-only feature.
    // Allow /setup_pet during onboarding (no pets yet), but block it for free users
    // once they already have at least one pet.
    if (state.matchedLocation == '/setup_pet' && storage.pets.isNotEmpty && !storage.isPremium) {
      return '/paywall';
    }

    if (isSplash) {
      if (!hasOnboarded) {
        return '/welcome';
      } else {
        return '/';
      }
    }
    return null;
  },
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const _SplashScreen(),
    ),
    GoRoute(
      path: '/welcome',
      builder: (context, state) => const WelcomeScreen(),
    ),
    GoRoute(
      path: '/setup_pet',
      builder: (context, state) => const PetSetupScreen(),
    ),
    GoRoute(
      path: '/setup_schedule',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        final name = extra?['name'] as String? ?? 'Luna';
        final type = extra?['type'] as String? ?? 'Dog';
        return ScheduleScreen(name: name, type: type);
      },
    ),
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/history',
      builder: (context, state) => const HistoryScreen(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/legal',
      builder: (context, state) => const LegalScreen(),
    ),
    GoRoute(
      path: '/paywall',
      pageBuilder: (context, state) => const MaterialPage(
        fullscreenDialog: true,
        child: PaywallScreen(),
      ),
    ),
  ],
);

class _SplashScreen extends StatefulWidget {
  const _SplashScreen();

  @override
  State<_SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<_SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Safety timeout: if initialization hasn't completed after 5 seconds,
    // navigate to welcome screen to avoid infinite spinner.
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        final storage = context.read<StorageService>();
        if (!storage.initialized) {
          context.go('/welcome');
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFFFAF7F2),
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
