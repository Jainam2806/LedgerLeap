import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/providers.dart';
import '../../features/auth/forgot_password_screen.dart';
import '../../features/auth/sign_in_screen.dart';
import '../../features/auth/sign_up_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/items/items_screen.dart';
import '../../features/members/invite_screen.dart';
import '../../features/members/members_screen.dart';
import '../../features/menu/firm_switcher_screen.dart';
import '../../features/menu/menu_screen.dart';
import '../../features/onboarding/create_firm_screen.dart';
import '../../features/onboarding/join_firm_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/parties/parties_screen.dart';
import '../../features/txns/new_txn_screen.dart';
import '../widgets/app_shell.dart';

const _authRoutes = {'/login', '/signup', '/forgot-password'};
const _onboardingSubRoutes = {'/onboarding/create', '/onboarding/join'};

/// Notifies go_router to re-evaluate [redirect] whenever auth or firm
/// membership state changes.
class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    ref.listen(authStateProvider, (_, __) => notifyListeners());
    ref.listen(userProfileProvider, (_, __) => notifyListeners());
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: '/dashboard',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final path = state.matchedLocation;
      final authAsync = ref.read(authStateProvider);
      if (authAsync.isLoading) return null;
      final user = authAsync.valueOrNull;

      if (user == null) {
        return _authRoutes.contains(path) ? null : '/login';
      }
      if (_authRoutes.contains(path)) return '/dashboard';

      if (path == '/onboarding') {
        final profileAsync = ref.read(userProfileProvider);
        if (profileAsync.isLoading) return null;
        final hasFirm = profileAsync.valueOrNull?.hasAnyFirm ?? false;
        return hasFirm ? '/dashboard' : null;
      }

      if (!_onboardingSubRoutes.contains(path)) {
        final profileAsync = ref.read(userProfileProvider);
        if (profileAsync.isLoading) return null;
        final hasFirm = profileAsync.valueOrNull?.hasAnyFirm ?? false;
        if (!hasFirm) return '/onboarding';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const SignInScreen()),
      GoRoute(path: '/signup', builder: (context, state) => const SignUpScreen()),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
        routes: [
          GoRoute(
            path: 'create',
            builder: (context, state) => const CreateFirmScreen(),
          ),
          GoRoute(
            path: 'join',
            builder: (context, state) => const JoinFirmScreen(),
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/dashboard',
              builder: (context, state) => const DashboardScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/parties',
              builder: (context, state) => const PartiesScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/new',
              builder: (context, state) => const NewTxnScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/items',
              builder: (context, state) => const ItemsScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/menu',
              builder: (context, state) => const MenuScreen(),
              routes: [
                GoRoute(
                  path: 'switch-firm',
                  builder: (context, state) => const FirmSwitcherScreen(),
                ),
                GoRoute(
                  path: 'members',
                  builder: (context, state) => const MembersScreen(),
                  routes: [
                    GoRoute(
                      path: 'invite',
                      builder: (context, state) => const InviteScreen(),
                    ),
                  ],
                ),
              ],
            ),
          ]),
        ],
      ),
    ],
  );
});
