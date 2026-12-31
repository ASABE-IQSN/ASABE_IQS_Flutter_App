import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart' hide Page;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config.dart';
import '../data/api.dart';
import '../data/feed.dart';

const livePath = 'live/';
const kinds = ['pull', 'maneuverability', 'durability'];
const kindNames = {'pull': 'Pull', 'maneuverability': 'Maneuverability', 'durability': 'Durability'};

/// One moment of a pull.
typedef PullPoint = ({double distance, double speed, double force});

/// The pull on track, as its readings arrive. Listeners repaint only the numbers
/// and the chart, not the page.
class PullTrace extends ChangeNotifier {
  final points = <PullPoint>[];
  int? _run;

  int? get run => _run;
  PullPoint? get latest => points.lastOrNull;

  void follow(int? run) {
    if (run == _run) return;
    _run = run;
    if (points.isEmpty) return;
    points.clear();
    notifyListeners();
  }

  void add(PullPoint point) {
    final last = latest;
    if (last != null && point.distance < last.distance) {
      if (last.distance - point.distance < 20) return; // The sled settling back.
      points.clear();
    }
    points.add(point);
    notifyListeners();
  }
}

/// The durability clock. The server sends it now and then, and it counts down
/// here in between.
class DurabilityClock {
  DurabilityClock(this.laps, this._remaining, this.running) : _since = DateTime.now();

  final int? laps;
  final double _remaining;
  final bool running;
  final DateTime _since;

  double get remaining =>
      running ? max(0, _remaining - DateTime.now().difference(_since).inMilliseconds / 1000) : _remaining;
}

@immutable
class LiveStatus {
  const LiveStatus({this.connected = false, this.runState});

  final bool connected;

  /// Newest state message. It can be ahead of the page, which takes a moment to load.
  final Json? runState;
}

/// Keeps the Live tab and open results up to date while the app is on screen.
class LiveController extends Notifier<LiveStatus> {
  final trace = PullTrace();
  final durabilityClock = ValueNotifier<DurabilityClock?>(null);
  final wheelSpeed = ValueNotifier<double?>(null);

  late final Feed _feed;
  final _random = Random();
  Timer? _refresh, _again, _regular;
  bool _visible = true;
  int? _durabilityRun;

  @override
  LiveStatus build() {
    _feed = Feed(
      url: Uri.parse('${Config.liveUrl}/api/stream'),
      onEvent: handle,
      onConnected: _connected,
      newClient: ref.read(feedClientProvider),
    );
    final lifecycle = AppLifecycleListener(
      onHide: () => _setVisible(false),
      onShow: () => _setVisible(true),
    );
    ref.listen(pageProvider(livePath), (_, page) => _loaded(page.value), fireImmediately: true);
    ref.onDispose(() {
      lifecycle.dispose();
      _feed.close();
      _refresh?.cancel();
      _again?.cancel();
      _regular?.cancel();
      trace.dispose();
      durabilityClock.dispose();
      wheelSpeed.dispose();
    });
    return const LiveStatus();
  }

  bool _eventOn = false;

  void _loaded(Page? page) {
    if (page == null) return;
    _eventOn = page.map['event'] != null;
    if (page.map['state'] case final Json loaded) {
      final known = stateOrNull?.runState;
      if (known == null || (loaded['seq'] as num) >= (known['seq'] as num)) _follow(loaded);
    }
    _connectIfNeeded();
  }

  void _setVisible(bool visible) {
    _visible = visible;
    if (visible) _refreshSoon(Duration.zero);
    _connectIfNeeded();
  }

  void _connectIfNeeded() {
    _regular?.cancel();
    if (_visible && _eventOn) {
      _feed.open();
      // Results can change without the run changing, such as a corrected distance.
      _regular = Timer.periodic(const Duration(seconds: 30), (_) => _refreshSoon(Duration.zero));
    } else {
      _feed.close();
      if (stateOrNull?.connected ?? false) Future(() => _connected(false));
    }
  }

  void _connected(bool connected) {
    if (!ref.mounted) return;
    state = LiveStatus(connected: connected, runState: state.runState);
    if (connected) _refreshSoon(Duration.zero); // Catch up on anything missed.
  }

  void _refreshSoon(Duration wait) {
    _refresh?.cancel();
    _refresh = Timer(wait, () {
      ref.read(pageProvider(livePath).notifier).refresh();
      ref.read(resultsVersionProvider.notifier).bump();
    });
  }

  void _follow(Json runState) {
    trace.follow(runState['pull']?['run_id'] as int?);
    final durability = runState['durability']?['run_id'] as int?;
    if (durability != _durabilityRun) {
      _durabilityRun = durability;
      durabilityClock.value = null;
      wheelSpeed.value = null;
    }
    if (stateOrNull != null) {
      state = LiveStatus(connected: state.connected, runState: runState);
    } else {
      Future(() {
        if (ref.mounted && state.runState == null) _follow(runState);
      });
    }
  }

  @visibleForTesting
  void handle(FeedEvent event) {
    final data = event.data;
    switch (event.name) {
      case 'run_state':
        if (data['seq'] == state.runState?['seq']) return;
        _follow(data);
        // Not all phones in the same instant.
        _refreshSoon(Duration(milliseconds: _random.nextInt(800)));
        // The official distance or laps are saved a few seconds after a run ends.
        _again?.cancel();
        _again = Timer(Duration(milliseconds: 6000 + _random.nextInt(2000)), () => _refreshSoon(Duration.zero));
      case 'data' when _isNow('pull', data):
        trace.add((
          distance: _number(data['distance']),
          speed: _number(data['speed_mph']),
          force: _number(data['force']),
        ));
      case 'load_toad' when _isNow('durability', data):
        wheelSpeed.value = _number(data['speed']);
      case 'dur_clock' when _isNow('durability', data):
        durabilityClock.value = DurabilityClock(
          (data['lap_count'] as num?)?.floor(),
          _number(data['time_remaining']),
          data['clock_running'] == true || data['clock_running'] == 1,
        );
    }
  }

  /// Whether a reading belongs to the run on track. On connecting, the server
  /// sends the last reading of each kind, which can be from an earlier run.
  bool _isNow(String kind, Json reading) {
    final run = state.runState?[kind] as Json?;
    if (run == null || run['track'] != 'running') return false;
    return _number(reading['ts']) >= _number(run['started_at']);
  }

  static double _number(Object? value) => value is num ? value.toDouble() : 0;
}

final liveProvider = NotifierProvider<LiveController, LiveStatus>(LiveController.new);
