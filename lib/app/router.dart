import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mydays/features/analytics/presentation/pages/analytics_placeholder_page.dart';
import 'package:mydays/features/auth/presentation/pages/sign_in_page.dart';
import 'package:mydays/features/auth/presentation/pages/sign_up_page.dart';
import 'package:mydays/features/auth/presentation/providers/auth_providers.dart';
import 'package:mydays/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:mydays/features/history/presentation/pages/history_placeholder_page.dart';
import 'package:mydays/features/schedule/presentation/pages/schedule_placeholder_page.dart';
import 'package:mydays/features/settings/presentation/pages/settings_page.dart';
import 'package:mydays/features/shell/presentation/pages/main_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final goRouterProvider = Provider<GoRouter>((ref) {
  final authRefresh = ValueNotifier<int>(0);

  ref.listen(authStateProvider, (_, _) {
    authRefresh.value++;
  });

  ref.onDispose(authRefresh.dispose);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/dashboard',
    refreshListenable: authRefresh,
    redirect: (context, state) {
      final auth = ref.read(authStateProvider);
      final loggingIn =
          state.matchedLocation == '/sign-in' || state.matchedLocation == '/sign-up';

      if (auth.isLoading) return null;

      final user = auth.asData?.value;
      if (user == null) {
        return loggingIn ? null : '/sign-in';
      }
      if (loggingIn) return '/dashboard';
      return null;
    },
    routes: [
      GoRoute(
        path: '/sign-in',
        builder: (context, state) => const SignInPage(),
      ),
      GoRoute(
        path: '/sign-up',
        builder: (context, state) => const SignUpPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/dashboard',
                builder: (context, state) => const DashboardPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/schedule',
                builder: (context, state) => const SchedulePlaceholderPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/history',
                builder: (context, state) => const HistoryPlaceholderPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/analytics',
                builder: (context, state) => const AnalyticsPlaceholderPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsPage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
