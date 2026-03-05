import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'core/theme.dart';
import 'features/home/home_page.dart';
import 'features/events/event_detail_page.dart';
import 'features/events/event_results_page.dart';
import 'features/teams/teams_list_page.dart';
import 'features/teams/team_detail_page.dart';
import 'features/teams/team_event_page.dart';
import 'features/tractors/tractors_list_page.dart';
import 'features/tractors/tractor_detail_page.dart';
import 'features/live/live_hub_page.dart';
import 'features/live/live_pull_page.dart';
import 'features/live/live_durability_page.dart';
import 'features/pulls/pull_detail_page.dart';
import 'features/durability/durability_run_page.dart';
import 'features/auth/login_page.dart';
import 'features/auth/account_page.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

int _parseId(GoRouterState state, [String key = 'id']) =>
    int.parse(state.pathParameters[key]!);

final _router = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/home',
  routes: [
    // Bottom nav shell
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) => _AppShell(child: child),
      routes: [
        GoRoute(
          path: '/home',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: HomePage()),
        ),
        GoRoute(
          path: '/live',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: LiveHubPage()),
        ),
        GoRoute(
          path: '/teams',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: TeamsListPage()),
        ),
        GoRoute(
          path: '/account',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: AccountPage()),
        ),
      ],
    ),

    // Detail routes (outside shell – full-screen push)
    GoRoute(
      path: '/events/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => EventDetailPage(eventId: _parseId(state)),
      routes: [
        GoRoute(
          path: 'results',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) =>
              EventResultsPage(eventId: _parseId(state)),
        ),
      ],
    ),
    GoRoute(
      path: '/teams/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => TeamDetailPage(teamId: _parseId(state)),
    ),
    GoRoute(
      path: '/team-events/:eventId/:teamId',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => TeamEventPage(
        eventId: int.parse(state.pathParameters['eventId']!),
        teamId: int.parse(state.pathParameters['teamId']!),
      ),
    ),
    GoRoute(
      path: '/tractors/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          TractorDetailPage(tractorId: _parseId(state)),
    ),
    GoRoute(
      path: '/pulls/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => PullDetailPage(pullId: _parseId(state)),
    ),
    GoRoute(
      path: '/durability-runs/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          DurabilityRunPage(runId: _parseId(state)),
    ),
    GoRoute(
      path: '/live/pull',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const LivePullPage(),
    ),
    GoRoute(
      path: '/live/durability',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const LiveDurabilityPage(),
    ),
    GoRoute(
      path: '/login',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const LoginPage(),
    ),
  ],
);

class QuarterScaleApp extends StatelessWidget {
  const QuarterScaleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'QuarterScale',
      theme: IqsTheme.darkTheme,
      routerConfig: _router,
    );
  }
}

class _AppShell extends StatelessWidget {
  const _AppShell({required this.child});
  final Widget child;

  static int _indexOf(String location) {
    if (location.startsWith('/live')) return 1;
    if (location.startsWith('/teams')) return 2;
    if (location.startsWith('/account')) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location =
        GoRouterState.of(context).uri.toString();
    final idx = _indexOf(location);

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: idx,
        onDestinationSelected: (i) {
          const tabs = ['/home', '/live', '/teams', '/account'];
          context.go(tabs[i]);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.event),
            selectedIcon: Icon(Icons.event, color: Colors.green),
            label: 'Events',
          ),
          NavigationDestination(
            icon: Icon(Icons.sensors),
            selectedIcon: Icon(Icons.sensors, color: Colors.green),
            label: 'Live',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups),
            selectedIcon: Icon(Icons.groups, color: Colors.green),
            label: 'Teams',
          ),
          NavigationDestination(
            icon: Icon(Icons.person),
            selectedIcon: Icon(Icons.person, color: Colors.green),
            label: 'Account',
          ),
        ],
      ),
    );
  }
}
