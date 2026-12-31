import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'about_page.dart';
import 'core/theme.dart';
import 'live/live_page.dart';
import 'live/schedule_page.dart';
import 'results/results_page.dart';
import 'results/run_page.dart';
import 'teams/team_event_page.dart';
import 'teams/team_page.dart';
import 'teams/teams_page.dart';
import 'tractors/tractor_page.dart';
import 'tractors/tractors_page.dart';

final _root = GlobalKey<NavigatorState>();

/// Each tab's list, so that tapping the tab again can scroll it to the top.
final _scrolls = List.generate(4, (_) => ScrollController());

int _id(GoRouterState state, [String name = 'id']) => int.parse(state.pathParameters[name]!);

GoRoute _page(String path, Widget Function(GoRouterState) build) =>
    GoRoute(path: path, parentNavigatorKey: _root, builder: (_, state) => build(state));

GoRouter buildRouter({String start = '/live'}) => GoRouter(
      navigatorKey: _root,
      initialLocation: start,
      routes: [
        // Keeps all four tabs alive, so each one stays where you left it.
        StatefulShellRoute.indexedStack(
          builder: (_, _, tabs) => _Tabs(tabs),
          branches: [
            for (final (path, page) in [
              ('/live', LivePage(scroll: _scrolls[0])),
              ('/results', ResultsPage(scroll: _scrolls[1])),
              ('/tractors', TractorsPage(scroll: _scrolls[2])),
              ('/teams', TeamsPage(scroll: _scrolls[3])),
            ])
              StatefulShellBranch(routes: [GoRoute(path: path, builder: (_, _) => page)]),
          ],
        ),
        _page('/runs/:kind/:id', (s) => RunPage(kind: s.pathParameters['kind']!, runId: _id(s))),
        _page('/tractors/:id', (s) => TractorPage(_id(s))),
        _page('/teams/:id', (s) => TeamPage(_id(s))),
        _page('/teams/:id/events/:event', (s) => TeamEventPage(teamId: _id(s), eventId: _id(s, 'event'))),
        _page('/schedule/:id', (s) => SchedulePage(_id(s))),
        _page('/about', (_) => const AboutPage()),
      ],
    );

class IqsApp extends StatefulWidget {
  const IqsApp({super.key, this.router});
  final GoRouter? router;

  @override
  State<IqsApp> createState() => _IqsAppState();
}

class _IqsAppState extends State<IqsApp> {
  late final _router = widget.router ?? buildRouter();
  static final _light = iqsTheme(Brightness.light), _dark = iqsTheme(Brightness.dark);

  @override
  Widget build(BuildContext context) => MaterialApp.router(
        title: 'IQS Connect',
        debugShowCheckedModeBanner: false,
        theme: _light,
        darkTheme: _dark,
        routerConfig: _router,
      );
}

class _Tabs extends StatelessWidget {
  const _Tabs(this.tabs);
  final StatefulNavigationShell tabs;

  void _select(int i) {
    HapticFeedback.selectionClick();
    if (i != tabs.currentIndex) return tabs.goBranch(i);
    final scroll = _scrolls[i];
    if (scroll.hasClients) {
      scroll.animateTo(0, duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: tabs,
        bottomNavigationBar: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(border: Border(top: BorderSide(color: context.colors.line))),
          child: NavigationBar(
            selectedIndex: tabs.currentIndex,
            onDestinationSelected: _select,
            destinations: const [
              NavigationDestination(
                  icon: Icon(Icons.sensors), label: 'Live'),
              NavigationDestination(
                  icon: Icon(Icons.leaderboard_outlined), selectedIcon: Icon(Icons.leaderboard), label: 'Results'),
              NavigationDestination(
                  icon: Icon(Icons.agriculture_outlined), selectedIcon: Icon(Icons.agriculture), label: 'Tractors'),
              NavigationDestination(
                  icon: Icon(Icons.groups_outlined), selectedIcon: Icon(Icons.groups), label: 'Teams'),
            ],
          ),
        ),
      );
}
