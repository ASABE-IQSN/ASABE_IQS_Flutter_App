import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iqs_flutter_app/data/api.dart';
import 'package:iqs_flutter_app/data/feed.dart';
import 'package:iqs_flutter_app/data/store.dart';

/// A stand-in for the website and the live feed.
class FakeServer {
  FakeServer(this.store);
  final Store store;

  /// Answers by path. A path that isn't here gives a 404.
  final answers = <String, Object?>{};
  final asked = <String>[];
  bool down = false;
  StreamController<List<int>>? feed;
  int feedsOpened = 0;

  void send(String name, Json data) => feed!.add(utf8.encode('event: $name\ndata: ${jsonEncode(data)}\n\n'));

  List<Override> get overrides => [
        storeProvider.overrideWithValue(store),
        httpProvider.overrideWithValue(MockClient((request) async {
          final url = request.url.toString().split('/api/v1/').last;
          asked.add(url);
          if (down) throw http.ClientException('no connection');
          if (!answers.containsKey(url)) return http.Response('{}', 404);
          return http.Response.bytes(utf8.encode(jsonEncode(answers[url])), 200);
        })),
        feedClientProvider.overrideWithValue(() => MockClient.streaming((_, _) async {
              feedsOpened++;
              if (down) throw http.ClientException('no connection');
              return http.StreamedResponse((feed = StreamController()).stream, 200);
            })),
      ];
}

Future<FakeServer> startServer() async {
  final store = await Store.inMemory();
  addTearDown(Hive.close);
  return FakeServer(store);
}

Json runState(int seq, {Json? pull, Json? durability}) =>
    {'seq': seq, 'ts': 1, 'event_id': 4, 'pull': pull, 'maneuverability': null, 'durability': durability};

Json section(int run, {String track = 'running', double startedAt = 100}) =>
    {'run_id': run, 'team_id': 7, 'team_name': 'Maple Ridge', 'track': track, 'open': track != 'stopped', 'started_at': startedAt};

Json livePage({Json? state, Json? current, List<Json> leaders = const [], List<Json> next = const []}) => {
      'event': {'event_id': 4, 'event_name': '2027 IQS'},
      'last_event': null,
      'next_event': null,
      'state': state ?? runState(1),
      'current': {'pull': current, 'maneuverability': null, 'durability': null},
      'next': {'pull': next, 'maneuverability': <Json>[], 'durability': <Json>[]},
      'leaders': {'pull': leaders, 'durability': <Json>[]},
      'hook': {'hook_id': 1, 'hook_name': '1000 lb Class'},
      'schedule': <Json>[],
      'streams': <String, String>{},
    };
