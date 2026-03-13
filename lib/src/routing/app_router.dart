import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../ui/auth/auth_screens.dart';
import '../ui/features/feature_screens.dart';
import '../ui/home/app_shell.dart';
import '../ui/pilot/pilot_screens.dart';
import '../view_models/session_view_model.dart';

GoRouter createRouter(SessionViewModel session) {
  return GoRouter(
    initialLocation: '/language',
    refreshListenable: session,
    redirect: (context, state) {
      final path = state.uri.path;
      final inAuthFlow = {
        '/language',
        '/login',
        '/otp',
        '/onboarding',
      }.contains(path);
      if (!session.languageChosen && path != '/language') return '/language';
      if (session.languageChosen && !session.signedIn) {
        if (path != '/login' && path != '/otp') return '/login';
        return null;
      }
      if (session.signedIn && !session.onboardingComplete) {
        return path == '/onboarding' ? null : '/onboarding';
      }
      if (session.signedIn && session.onboardingComplete && inAuthFlow) {
        return '/dashboard';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/language',
        builder: (context, state) => const LanguageScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/otp', builder: (context, state) => const OtpScreen()),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            AppShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => const PilotHomeScreen(),
          ),
          GoRoute(
            path: '/tasks',
            builder: (context, state) => const TasksScreen(),
          ),
          GoRoute(
            path: '/farm',
            builder: (context, state) => const FarmScreen(),
          ),
          GoRoute(
            path: '/market',
            builder: (context, state) => const MarketScreen(),
          ),
          GoRoute(
            path: '/schemes',
            builder: (context, state) => const SchemesScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/diagnosis',
        builder: (context, state) => const DiagnosisScreen(),
      ),
      GoRoute(path: '/assistant', redirect: (context, state) => '/copilot'),
      GoRoute(
        path: '/copilot',
        builder: (context, state) => const CopilotConversationScreen(),
      ),
      GoRoute(
        path: '/alerts',
        builder: (context, state) => const AlertsScreen(),
      ),
      GoRoute(
        path: '/expert-case',
        builder: (context, state) => const ExpertCaseScreen(),
      ),
      GoRoute(
        path: '/learning',
        builder: (context, state) => const LearningScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: SafeArea(
        child: Center(child: Text(state.error?.toString() ?? 'Page not found')),
      ),
    ),
  );
}
