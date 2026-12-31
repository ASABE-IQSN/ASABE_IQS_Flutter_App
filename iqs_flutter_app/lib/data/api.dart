import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../core/config.dart';
import 'store.dart';

typedef Json = Map<String, dynamic>;

final httpProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

/// How far the server's clock is ahead of the phone's, for counting down to a
/// time that the server gave.
class ServerClock {
  Duration ahead = Duration.zero;

  void read(String? dateHeader) {
    final date = _httpDate(dateHeader);
    if (date == null) return;
    final gap = date.difference(DateTime.now());
    // The header has whole seconds, so ignore small differences.
    ahead = gap.abs() > const Duration(milliseconds: 1500) ? gap : Duration.zero;
  }

  static DateTime? _httpDate(String? text) {
    try {
      return text == null ? null : parseHttpDate(text);
    } on FormatException {
      return null;
    }
  }
}

final serverClockProvider = Provider<ServerClock>((ref) => ServerClock());

/// The answer to one request, and whether it is the newest there is.
@immutable
class Page {
  const Page(this.data, this.at, {this.failed = false});

  final Object? data;
  final DateTime at;

  /// The last try to update it didn't work, so this is an older answer.
  final bool failed;

  Json get map => data! as Json;
  List<Json> get list => (data! as List).cast<Json>();
}

/// Goes up when a run starts, ends or changes, so open results update themselves.
class ResultsVersion extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

final resultsVersionProvider = NotifierProvider<ResultsVersion, int>(ResultsVersion.new);

/// One page of the website's API, by path. Shows the saved answer first, if
/// there is one, then the new one when it arrives.
class PageNotifier extends AsyncNotifier<Page> {
  PageNotifier(this.path);
  final String path;

  @override
  Future<Page> build() async {
    if (path.startsWith('events/')) {
      ref.listen(resultsVersionProvider, (_, _) => refresh());
    }
    final saved = ref.read(storeProvider).page(path);
    if (saved == null) return _fetch();
    Future(refresh);
    return Page(saved.data, saved.at);
  }

  Future<void> refresh() async {
    try {
      final page = await _fetch();
      if (ref.mounted) state = AsyncData(page);
    } catch (error, stack) {
      if (!ref.mounted) return;
      final old = state.value;
      state = old == null ? AsyncError(error, stack) : AsyncData(Page(old.data, old.at, failed: true));
    }
  }

  Future<Page> _fetch() async {
    final response = await ref
        .read(httpProvider)
        .get(Uri.parse('${Config.siteUrl}/api/v1/$path'), headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) throw http.ClientException('HTTP ${response.statusCode}');
    if (ref.mounted) ref.read(serverClockProvider).read(response.headers['date']);
    final body = utf8.decode(response.bodyBytes);
    // Long charts would hold up scrolling if they were decoded on the main thread.
    final data = body.length > 50000 ? await compute(jsonDecode, body) : jsonDecode(body);
    final now = DateTime.now();
    if (ref.mounted) unawaited(ref.read(storeProvider).savePage(path, body, now));
    return Page(data, now);
  }
}

final pageProvider = AsyncNotifierProvider.autoDispose.family<PageNotifier, Page, String>(
  PageNotifier.new,
  retry: (_, _) => null, // The page itself offers "Try again".
);
