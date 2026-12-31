import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart' hide matches;
import 'package:iqs_flutter_app/core/format.dart';
import 'package:iqs_flutter_app/data/api.dart';
import 'package:iqs_flutter_app/data/photo.dart';
import 'package:iqs_flutter_app/data/store.dart';
import 'package:iqs_flutter_app/teams/team_page.dart';
import 'package:iqs_flutter_app/widgets/common.dart';

import 'helpers.dart';

void main() {
  late FakeServer server;
  late ProviderContainer app;

  setUp(() async {
    server = await startServer();
    app = ProviderContainer(overrides: server.overrides);
    addTearDown(app.dispose);
  });

  test('shows the saved page first, then the new one', () async {
    await server.store.savePage('teams/', '["old"]', DateTime(2027));
    server.answers['teams/'] = ['new'];
    final seen = <Object?>[];
    app.listen(pageProvider('teams/'), (_, page) => seen.add(page.value?.data), fireImmediately: true);
    await pumpEventQueue();
    expect(seen.nonNulls, [['old'], ['new']]);
    expect(server.store.page('teams/')?.data, ['new']);
  });

  test('keeps the old page, and says so, without a connection', () async {
    await server.store.savePage('teams/', '["old"]', DateTime(2027));
    server.down = true;
    app.listen(pageProvider('teams/'), (_, _) {});
    await pumpEventQueue();
    final page = app.read(pageProvider('teams/')).value!;
    expect(page.data, ['old']);
    expect((page.failed, page.at), (true, DateTime(2027)));
  });

  test('fails when there is nothing saved either', () async {
    server.down = true;
    app.listen(pageProvider('teams/'), (_, _) {});
    await pumpEventQueue();
    expect(app.read(pageProvider('teams/')).hasError, true);
  });

  test('a run change updates open results, and nothing else', () async {
    server.answers.addAll({'events/4/pulls/': [], 'teams/': []});
    app.listen(pageProvider('events/4/pulls/'), (_, _) {});
    app.listen(pageProvider('teams/'), (_, _) {});
    await pumpEventQueue();
    server.asked.clear();
    app.read(resultsVersionProvider.notifier).bump();
    await pumpEventQueue();
    expect(server.asked, ['events/4/pulls/']);
  });

  test('favorites are saved', () {
    app.read(favoritesProvider.notifier)
      ..toggle(3)
      ..toggle(5)
      ..toggle(3);
    expect(app.read(favoritesProvider), {5});
    expect(server.store.favorites, {5});
  });

  test('photos come in sizes, or as one file from an older website', () {
    final photo = Photo.of({'photo': {'thumb': '/t.jpg', 'large': '/l.jpg', 'full': '/f.jpg'}, 'caption': null})!;
    expect(photo.thumb, endsWith('/t.jpg'));
    expect(Photo.of({'link': 'tractors/a.jpg'})!.thumb, endsWith('/media/tractors/a.jpg'));
    expect(Photo.of({'photo': null, 'link': null}), null);
  });

  test('times show as they are at the event', () {
    expect(timeOfDay(eventTime('2027-05-29T13:30:00Z')), contains('1:30'));
  });

  test("reads how far off the phone's clock is", () {
    final clock = ServerClock()..read('Fri, 01 Jan 2100 00:00:00 GMT');
    expect(clock.ahead.inDays, greaterThan(10000));
    clock.read('nonsense');
    expect(clock.ahead.inDays, greaterThan(10000));
  });

  test('numbers', () {
    expect([1, 2, 3, 4, 11, 22, 113].map(ordinal), ['1st', '2nd', '3rd', '4th', '11th', '22nd', '113th']);
    expect(clock(61.2), '1:02');
    expect(clock(-3), '0:00');
    expect(points(1789), '1,789');
  });

  test('search needs every word', () {
    expect(matches('maple 2027', ['Maple Ridge', 2027]), true);
    expect(matches('maple 2026', ['Maple Ridge', 2027]), false);
  });

  test('team links work from a name or a whole address', () {
    final links = teamLinks({'instagram': 'iqs', 'linkedin': 'https://linkedin.com/company/iqs', 'website': 'iqs.org'});
    expect(links.values.map((l) => '$l'),
        ['https://instagram.com/iqs', 'https://linkedin.com/company/iqs', 'https://iqs.org']);
  });
}
