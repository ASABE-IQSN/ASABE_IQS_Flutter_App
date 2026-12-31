import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

/// One message on the live feed.
typedef FeedEvent = ({String name, Map<String, dynamic> data});

/// Turns the live feed's text (server-sent events) into messages.
Stream<FeedEvent> readEvents(Stream<List<int>> bytes) async* {
  var name = 'message';
  final data = <String>[];
  await for (final line in bytes.transform(utf8.decoder).transform(const LineSplitter())) {
    if (line.isEmpty) {
      if (data.isNotEmpty) {
        try {
          final body = jsonDecode(data.join('\n'));
          if (body is Map<String, dynamic>) yield (name: name, data: body);
        } on FormatException {
          // Skip a broken message rather than lose the feed.
        }
      }
      name = 'message';
      data.clear();
    } else if (line.startsWith('event:')) {
      name = line.substring(6).trim();
    } else if (line.startsWith('data:')) {
      data.add(line.substring(5).trimLeft());
    }
  }
}

/// A feed has a connection of its own, which it closes to hang up.
final feedClientProvider = Provider<http.Client Function()>((ref) => http.Client.new);

/// Stays connected to the live feed for as long as it is open.
class Feed {
  Feed({required this.url, required this.onEvent, required this.onConnected, required this.newClient});

  final Uri url;
  final void Function(FeedEvent) onEvent;
  final ValueChanged<bool> onConnected;
  final http.Client Function() newClient;

  // The server sends something at least every 20 seconds, even when idle.
  static const silence = Duration(seconds: 30);
  static const _longestWait = 10;

  final _random = Random();
  http.Client? _client;
  Timer? _retry;
  bool _open = false;
  int _failures = 0;
  int _attempt = 0;

  void open() {
    if (_open) return;
    _open = true;
    _failures = 0;
    _connect();
  }

  void close() {
    _open = false;
    _attempt++;
    _retry?.cancel();
    _client?.close();
    _client = null;
  }

  Future<void> _connect() async {
    final attempt = ++_attempt;
    final client = _client = newClient();
    try {
      final request = http.Request('GET', url)..headers['Accept'] = 'text/event-stream';
      final response = await client.send(request).timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) throw http.ClientException('HTTP ${response.statusCode}');
      if (attempt != _attempt) return;
      _failures = 0;
      onConnected(true);
      await for (final event in readEvents(response.stream.timeout(silence))) {
        if (attempt != _attempt) return;
        onEvent(event);
      }
    } catch (error) {
      debugPrint('Live feed: $error');
    } finally {
      client.close();
    }
    if (attempt != _attempt || !_open) return;
    onConnected(false);
    // Spread out, so a restarted server isn't hit by every phone at once.
    final wait = min(_longestWait, 1 << min(_failures++, 4)) * (.5 + _random.nextDouble() / 2);
    _retry = Timer(Duration(milliseconds: (wait * 1000).round()), _connect);
  }
}
