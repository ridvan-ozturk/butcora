import 'package:go_router/go_router.dart';

import '../../features/home/home_screen.dart';
import '../../features/more/more_screen.dart';
import '../../features/shell/main_shell.dart';
import '../../features/stats/stats_screen.dart';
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
          GoRoute(path: '/more', builder: (_, _) => const MoreScreen()),
        ]),
      ],
    ),
  ],
);
