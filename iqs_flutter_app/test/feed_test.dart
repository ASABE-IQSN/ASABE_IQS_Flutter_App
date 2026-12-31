import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:iqs_flutter_app/data/feed.dart';

void main() {
  test('reads events, even when they arrive in pieces', () async {
    const sent = ': ping\n\nevent: data\ndata: {"distance": 12.5}\n\nevent: run_state\r\ndata: {"seq": 3}\r\n\r\n';
    final bytes = utf8.encode(sent);
    final pieces = [for (var i = 0; i < bytes.length; i += 7) bytes.sublist(i, (i + 7).clamp(0, bytes.length))];
    final events = await readEvents(Stream.fromIterable(pieces)).toList();
    final real = events.where((e) => e.data.isNotEmpty).toList();
    expect(real.map((e) => e.name), ['data', 'run_state']);
    expect(real.first.data['distance'], 12.5);
    expect(real.last.data['seq'], 3);
  });
}
