import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iqs_flutter_app/data/api.dart';
import 'package:iqs_flutter_app/live/live_controller.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeServer server;
  late ProviderContainer app;
  late LiveController live;

  setUp(() async {
    server = await startServer();
    server.answers['live/'] = livePage();
    app = ProviderContainer(overrides: server.overrides);
    addTearDown(app.dispose);
    app.listen(liveProvider, (_, _) {});
    live = app.read(liveProvider.notifier);
    await pumpEventQueue();
  });

  void reading(double distance, {double ts = 200}) =>
      live.handle((name: 'data', data: {'distance': distance, 'speed_mph': 5, 'force': 900, 'ts': ts}));

  test('connects during an event and not between events', () async {
    expect(app.read(liveProvider).connected, true);
    server.answers['live/'] = {'event': null, 'last_event': null, 'next_event': null};
    await app.read(pageProvider(livePath).notifier).refresh();
    await pumpEventQueue();
    expect(app.read(liveProvider).connected, false);
    expect(server.feedsOpened, 1);
  });

  test('follows the pull on track', () async {
    server.send('run_state', runState(2, pull: section(9)));
    await pumpEventQueue();
    expect(app.read(liveProvider).runState!['pull']['run_id'], 9);
    reading(10);
    reading(12);
    expect(live.trace.points.map((p) => p.distance), [10, 12]);
  });

  test('ignores readings from before the run, and while it is held or over', () {
    reading(50);
    live.handle((name: 'run_state', data: runState(2, pull: section(9))));
    reading(50, ts: 99);
    expect(live.trace.points, isEmpty);
    live.handle((name: 'run_state', data: runState(3, pull: section(9, track: 'held'))));
    reading(51);
    expect(live.trace.points, isEmpty);
  });

  test('starts the chart over for the next pull, or when the sled resets', () {
    live.handle((name: 'run_state', data: runState(2, pull: section(9))));
    reading(80);
    reading(79.5); // Settling back.
    expect(live.trace.points.length, 1);
    reading(0);
    expect(live.trace.points.single.distance, 0);
    live.handle((name: 'run_state', data: runState(3, pull: section(10))));
    expect(live.trace.points, isEmpty);
  });

  test('an older page does not undo a newer state', () async {
    live.handle((name: 'run_state', data: runState(5, pull: section(9))));
    await app.read(pageProvider(livePath).notifier).refresh(); // Still says 1.
    await pumpEventQueue();
    expect(app.read(liveProvider).runState!['seq'], 5);
  });

  test('a run change reloads the page', () async {
    server.asked.clear();
    server.send('run_state', runState(2, pull: section(9)));
    await Future<void>.delayed(const Duration(milliseconds: 900));
    expect(server.asked, contains('live/'));
  });

  test('counts the durability clock down between messages', () async {
    live.handle((name: 'run_state', data: runState(2, durability: section(3))));
    live.handle((name: 'dur_clock', data: {'lap_count': 4, 'time_remaining': 60, 'clock_running': true, 'ts': 200}));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(live.durabilityClock.value!.laps, 4);
    expect(live.durabilityClock.value!.remaining, inExclusiveRange(55, 60));
  });

  test('uses the clock from the website when it has one, and laps from the site', () {
    final now = DateTime.now().millisecondsSinceEpoch / 1000;
    Json state(int seq, Json clock) => runState(seq, durability: {...section(3), 'clock': clock});
    live.handle((name: 'run_state', data: state(2, {'running': true, 'remaining_s': 600, 'as_of': now - 60})));
    live.handle((name: 'dur_clock', data: {'lap_count': 7, 'time_remaining': 1200, 'clock_running': false, 'ts': 200}));
    expect(live.durabilityClock.value!.remaining, closeTo(540, 2));
    expect(live.durabilityClock.value!.laps, 7);
    live.handle((name: 'run_state', data: state(3, {'running': false, 'remaining_s': 530, 'as_of': null})));
    expect((live.durabilityClock.value!.remaining, live.durabilityClock.value!.laps), (530, 7));
  });

  test('a phone with a wrong clock shows the right time left', () {
    final serverNow = DateTime.now().add(const Duration(minutes: 5));
    app.read(serverClockProvider).ahead = const Duration(minutes: 5);
    live.handle((
      name: 'run_state',
      data: runState(2, durability: {
        ...section(3),
        'clock': {'running': true, 'remaining_s': 600, 'as_of': serverNow.millisecondsSinceEpoch / 1000 - 60},
      })
    ));
    expect(live.durabilityClock.value!.remaining, closeTo(540, 2));
  });

  test('comes back after losing the connection', () async {
    await server.feed!.close();
    await pumpEventQueue();
    expect(app.read(liveProvider).connected, false);
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    expect((app.read(liveProvider).connected, server.feedsOpened), (true, 2));
  });
}
