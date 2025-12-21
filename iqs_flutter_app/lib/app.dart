import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'features/events/events_list_page.dart';
import 'features/events/event_home_page.dart';
import 'features/events/event_teams_page.dart';
import 'features/events/event_schedule_page.dart';
import 'features/live/live_page.dart';

final _router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const EventsListPage(),
      routes: [
        GoRoute(
          path: 'events/:id',
          builder: (context, state) {
            final id = int.parse(state.pathParameters['id']!);
            return EventHomePage(eventId: id);
          },
          routes: [
            GoRoute(
              path: 'teams',
              builder: (context, state) {
                final id = int.parse(state.pathParameters['id']!);
                return EventTeamsPage(eventId: id);
              },
            ),
            GoRoute(
              path: 'schedule',
              builder: (context, state) {
                final id = int.parse(state.pathParameters['id']!);
                return EventSchedulePage(eventId: id);
              },
            ),
            GoRoute(
              path: 'live',
              builder: (context, state) {
                final id = int.parse(state.pathParameters['id']!);
                return LivePage(eventId: id);
              },
            ),
          ],
        ),
      ],
    ),
  ],
);

class QuarterScaleApp extends StatelessWidget {
  const QuarterScaleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'QuarterScale',
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      routerConfig: _router,
    );
  }
}
