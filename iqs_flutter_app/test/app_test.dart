import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iqs_flutter_app/app.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  late FakeServer server;
  setUp(() async => server = await startServer());

  Future<void> open(WidgetTester tester, String page) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: server.overrides,
      child: IqsApp(router: buildRouter(start: page)),
    ));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    unawaited(server.feed?.close());
    await tester.pump(const Duration(seconds: 1));
  }

  final pulls = [
    {
      'hook_id': 1,
      'hook_name': '1000 lb Class',
      'pulls': [
        {'pull_id': 1, 'team_id': 1, 'team_name': 'Short', 'state': 'COMPLETED', 'final_distance': 90.0},
        {'pull_id': 2, 'team_id': 2, 'team_name': 'Long', 'state': 'COMPLETED', 'final_distance': 210.5},
        {'pull_id': 3, 'team_id': 3, 'team_name': 'Broken', 'state': 'DNC', 'final_distance': null},
        {'pull_id': 4, 'team_id': 4, 'team_name': 'Waiting', 'state': 'SCHEDULED', 'final_distance': null},
      ],
    },
  ];
  final events = [
    {'event_id': 4, 'event_name': '2027 IQS', 'event_datetime': '2027-05-29T00:00:00Z', 'event_active': true},
  ];

  testWidgets('shows the pull on track with its place so far', (tester) async {
    server.answers['live/'] = livePage(
      state: runState(2, pull: section(9)),
      current: {'run_id': 9, 'state': 'RUNNING', 'team_id': 7, 'team_name': 'Maple Ridge', 'tractor_name': 'MR 2027', 'photo': null},
      leaders: [
        {'run_id': 1, 'team_id': 1, 'team_name': 'Lakeshore', 'state': 'COMPLETED', 'distance': 200.0, 'photo': null},
      ],
    );
    await open(tester, '/live');
    server.send('data', {'distance': 150.0, 'speed_mph': 5.5, 'force': 1200, 'ts': 200});
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump();
    expect(find.text('PULL NOW'), findsOneWidget);
    expect(find.text('150.0'), findsOneWidget);
    expect(find.text('2nd so far, 50.0 ft from 1st'), findsOneWidget);
    await close(tester);
  });

  testWidgets('ranks pulls and keeps the others apart', (tester) async {
    server.answers.addAll({'events/': events, 'events/4/pulls/': pulls});
    await open(tester, '/results');
    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(top('Long'), lessThan(top('Short')));
    expect(top('Short'), lessThan(top('Still to run (1)')));
    expect(top('Waiting'), lessThan(top('Did not compete')));
    expect(top('Did not compete'), lessThan(top('Broken')));
    await close(tester);
  });

  testWidgets('hides scores until they are released', (tester) async {
    server.answers.addAll({
      'events/': events,
      'events/4/pulls/': pulls,
      'events/4/results/': {'event_id': 4, 'scores_released': false, 'categories': []},
      'events/4/teams/': [
        {'team_id': 1, 'team_name': 'Short', 'total_score': 999},
      ],
    });
    await open(tester, '/results');
    await tester.ensureVisible(find.text('Scores'));
    await tester.tap(find.text('Scores'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text("Scores aren't out yet"), findsOneWidget);
    expect(find.text('999'), findsNothing);
    await close(tester);
  });

  testWidgets('offers to try again when nothing loads', (tester) async {
    server.down = true;
    await open(tester, '/teams');
    expect(find.text("Couldn't load this"), findsOneWidget);
    server
      ..down = false
      ..answers['teams/'] = [
        {
          'name': 'A Team',
          'teams': [
            {'team_id': 1, 'team_name': 'Maple Ridge'},
          ],
        },
      ];
    await tester.tap(find.text('Try again'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Maple Ridge'), findsOneWidget);
    await tester.tap(find.byTooltip('Add to favorites'));
    await tester.pump();
    expect(find.text('Favorites'), findsOneWidget);
    await close(tester);
  });
}
