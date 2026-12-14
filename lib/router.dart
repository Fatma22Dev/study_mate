import 'package:go_router/go_router.dart';

import 'data.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding_screen.dart';
import 'screens/subject_details_screen.dart';

final router = GoRouter(
  initialLocation: '/home',
  refreshListenable: appState,
  redirect: (context, state) {
    final atOnboarding = state.matchedLocation == '/onboarding';
    if (!appState.onboardingDone && !atOnboarding) return '/onboarding';
    if (appState.onboardingDone && atOnboarding) return '/home';
    return null;
  },
  routes: [
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(path: '/home', builder: (context, state) => const MainShell()),
    GoRoute(
      path: '/subject/:index',
      builder: (context, state) {
        final index = int.parse(state.pathParameters['index']!);
        return SubjectDetailsScreen(subject: appState.subjects[index]);
      },
    ),
  ],
);
