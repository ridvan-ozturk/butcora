import 'package:go_router/go_router.dart';

import '../../features/accounts/accounts_screen.dart';
import '../../features/budgets/budgets_screen.dart';
import '../../features/categories/categories_screen.dart';
import '../../features/goals/goals_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/more/more_screen.dart';
import '../../features/shell/main_shell.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/stats/stats_screen.dart';
import '../../features/subscriptions/subscriptions_screen.dart';
import '../../features/transactions/transaction_form_screen.dart';
import '../../features/transactions/transactions_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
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
  ],
);
