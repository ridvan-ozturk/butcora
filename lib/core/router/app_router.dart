import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/providers.dart';
import '../../features/about/about_screen.dart';
import '../../features/accounts/accounts_screen.dart';
import '../../features/budgets/budgets_screen.dart';
import '../../features/categories/categories_screen.dart';
import '../../features/cooling/cooling_screen.dart';
import '../../core/logic/what_if.dart';
import '../../features/future/future_screen.dart';
import '../../features/goals/goals_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/more/more_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/regret/regret_widgets.dart';
import '../../features/shell/main_shell.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/stats/stats_screen.dart';
import '../../features/subscriptions/subscriptions_screen.dart';
import '../../features/transactions/transaction_form_screen.dart';
import '../../features/transactions/transactions_screen.dart';
import '../../features/what_if/what_if_screen.dart';
import '../../features/wrapped/wrapped_screen.dart';

/// Uygulama router'ı. İlk açılışta tanıtım bitmeden başka sayfaya gidilmez.
final routerProvider = Provider<GoRouter>((ref) {
  final db = ref.read(databaseProvider);
  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final done = db.settings.get().onboardingDone;
      final atOnboarding = state.matchedLocation == '/onboarding';
      if (!done && !atOnboarding) return '/onboarding';
      if (done && atOnboarding) return '/';
      return null;
    },
    routes: _routes,
  );
});

final _routes = <RouteBase>[
    GoRoute(
      path: '/onboarding',
      builder: (_, _) => const OnboardingScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => MainShell(shell: shell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/transactions',
            builder: (_, _) => const TransactionsScreen(),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/stats', builder: (_, _) => const StatsScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/more',
            builder: (_, _) => const MoreScreen(),
            routes: [
              GoRoute(
                path: 'accounts',
                builder: (_, _) => const AccountsScreen(),
              ),
              GoRoute(
                path: 'categories',
                builder: (_, _) => const CategoriesScreen(),
              ),
              GoRoute(
                path: 'budgets',
                builder: (_, _) => const BudgetsScreen(),
              ),
            ],
          ),
        ]),
      ],
    ),

    // Alt menünün üstünde tam ekran açılan sayfalar (birden çok yerden açılır).
    GoRoute(
      path: '/subscriptions',
      builder: (_, _) => const SubscriptionsScreen(),
    ),
    GoRoute(
      path: '/settings',
      builder: (_, _) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/about',
      builder: (_, _) => const AboutScreen(),
    ),
    GoRoute(
      path: '/regret',
      builder: (_, _) => const RegretScreen(),
    ),
    GoRoute(
      path: '/cooling',
      builder: (_, _) => const CoolingScreen(),
    ),
    GoRoute(
      path: '/future',
      builder: (_, state) {
        // extra: Ya Olsaydı? senaryosu (aylık tasarruf, kapatılan abonelikler).
        final scenario = state.extra is WhatIfScenario ? state.extra! as WhatIfScenario : null;
        return FutureScreen(
          extraMonthlySaving: scenario?.monthlySaving ?? 0,
          cancelledSubscriptionIds: scenario?.cancelledSubscriptionIds ?? const {},
        );
      },
    ),
    GoRoute(
      path: '/what-if',
      builder: (_, _) => const WhatIfScreen(),
    ),
    GoRoute(
      path: '/wrapped',
      builder: (_, _) => const WrappedScreen(),
    ),
    GoRoute(
      path: '/goals',
      builder: (_, _) => const GoalsScreen(),
    ),
    GoRoute(
      path: '/transaction/new',
      builder: (_, _) => const TransactionFormScreen(),
    ),
    GoRoute(
      path: '/transaction/:id',
      builder: (_, state) =>
          TransactionFormScreen(transactionId: state.pathParameters['id']),
    ),
];
