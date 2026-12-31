import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../data/api.dart';
import '../data/photo.dart';
import '../widgets/api_page.dart';
import '../widgets/common.dart';
import '../widgets/photos.dart';
import '../widgets/video.dart';
import 'live_controller.dart';
import 'now_card.dart';

class LivePage extends ConsumerStatefulWidget {
  const LivePage({super.key, required this.scroll});
  final ScrollController scroll;

  @override
  ConsumerState<LivePage> createState() => _LivePageState();
}

class _LivePageState extends ConsumerState<LivePage> {
  String? _picked; // The stream someone chose, when there is more than one.

  @override
  Widget build(BuildContext context) {
    final live = ref.watch(liveProvider);
    final page = ref.watch(pageProvider(livePath)).value;
    final event = page?.map['event'] as Json?;
    final light = Theme.of(context).brightness == Brightness.light;
    return Scaffold(
      appBar: AppBar(
        title: Image.asset('assets/images/logo_${light ? 'navy' : 'white'}.png',
            height: 38, semanticLabel: 'International Quarter Scale'),
        actions: [
          if (event != null) _Connection(live.connected),
          IconButton(
              tooltip: 'About', icon: const Icon(Icons.info_outline), onPressed: () => context.push('/about')),
        ],
      ),
      body: LayoutBuilder(builder: (context, box) {
        final video = event == null ? const <Widget>[] : _video(page!, live);
        final content = ApiPage(
          livePath,
          controller: widget.scroll,
          slivers: (page) => [
            SliverList.list(
              children: page.map['event'] == null ? _betweenEvents(page.map) : _during(page, live),
            ),
          ],
        );
        // The video stays in view: above the numbers, or beside them on a
        // tablet or a phone turned sideways. The Flex keeps it playing through a turn.
        final wide = box.maxWidth >= 700;
        return SafeArea(
          top: false,
          bottom: false,
          child: Flex(
            direction: wide ? Axis.horizontal : Axis.vertical,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (video.isNotEmpty)
                Flexible(
                  flex: wide ? 3 : 0,
                  child: Column(
                      mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: video),
                ),
              Expanded(flex: 2, child: content),
            ],
          ),
        );
      }),
    );
  }

  /// The runs on track, with a pull first. Without a connection, an old answer
  /// can't say what is on track now.
  List<String> _onTrack(Page loaded, LiveStatus live) {
    if (!live.connected && DateTime.now().difference(loaded.at) > const Duration(minutes: 2)) return const [];
    final state = live.runState ?? loaded.map['state'] as Json?;
    return [for (final kind in kinds) if ((state?[kind]?['track'] ?? 'stopped') != 'stopped') kind];
  }

  List<Widget> _video(Page loaded, LiveStatus live) {
    final page = loaded.map;
    final streams = (page['streams'] as Json? ?? {}).cast<String, String>();
    if (streams.isEmpty) return const [];
    final onTrack = _onTrack(loaded, live).where(streams.containsKey).toList();
    // Two events at once can have a stream each. The same stream is only offered once.
    final choices = <String, String>{};
    for (final kind in onTrack) {
      if (!choices.keys.any((k) => streams[k] == streams[kind])) choices[kind] = kindNames[kind]!;
    }
    final kind = choices.containsKey(_picked)
        ? _picked!
        : onTrack.firstOrNull ?? kinds.firstWhere(streams.containsKey);
    final run = page['current']?[kind] as Json?;
    return [
      VideoBox(
        videoId: streams[kind]!,
        label: switch (onTrack.isEmpty ? '' : kind) {
          'pull' => 'Watch this pull live',
          'maneuverability' => 'Watch maneuverability live',
          'durability' => 'Watch durability live',
          _ => 'Watch the stream',
        },
        live: true,
        photo: Photo.of(run),
      ),
      if (choices.length > 1)
        Choices(options: choices, selected: kind, onSelected: (k) => setState(() => _picked = k)),
    ];
  }

  List<Widget> _during(Page loaded, LiveStatus live) {
    final page = loaded.map;
    final state = live.runState ?? page['state'] as Json?;
    final onTrack = _onTrack(loaded, live);
    // With nothing on track, the events under way are the ones with a run picked.
    // The one that ran last comes first.
    num ended(String kind) => state?[kind]?['ended_at'] as num? ?? 0;
    final shown = onTrack.isNotEmpty
        ? onTrack
        : ([for (final kind in kinds) if (state?[kind] != null) kind]..sort((a, b) => ended(b).compareTo(ended(a))));
    final next = page['next'] as Json, leaders = page['leaders'] as Json;
    final hook = page['hook']?['hook_name'] as String?;
    final schedule = (page['schedule'] as List).cast<Json>();
    return [
      const SizedBox(height: 16),
      for (final kind in onTrack) NowCard(kind: kind, page: page, section: state![kind] as Json),
      if (onTrack.isEmpty) _Idle(page, shown, ref.read(liveProvider.notifier).trace),
      for (final kind in shown) ...[
        if ((next[kind] as List).isNotEmpty) ...[
          SectionTitle(shown.length > 1 ? 'Up next: ${kindNames[kind]!.toLowerCase()}' : 'Up next'),
          _runs(kind, next[kind] as List, (run) => (null, run['state'] == 'SCHEDULED' ? null : stateLabel(run['state'] as String))),
        ],
        if ((leaders[kind] as List? ?? []).isNotEmpty) ...[
          SectionTitle(kind == 'pull' ? 'Leaders${hook == null ? '' : ': $hook'}' : 'Durability leaders'),
          _runs(kind, leaders[kind] as List,
              (run) => (kind == 'pull' ? feet(run['distance'] as num?) : '${run['laps']} laps', null), ranked: true),
        ],
      ],
      if (schedule.isNotEmpty) ...[
        SectionTitle('Today', action: 'Full schedule', onAction: () => context.push('/schedule/${page['event']['event_id']}')),
        RowsCard(children: [for (final item in schedule) ScheduleRow(item)]),
      ],
    ];
  }

  Widget _runs(String kind, List<dynamic> runs, (String?, String?) Function(Json) about, {bool ranked = false}) =>
      RowsCard(children: [
        for (final (i, run) in runs.cast<Json>().indexed)
          TeamRow(
            teamId: run['team_id'] as int?,
            name: run['team_name'] as String,
            rank: ranked ? i + 1 : null,
            value: about(run).$1,
            detail: about(run).$2,
            photo: Photo.of(run),
            showPhoto: true,
            onTap: () => context.openRun(kind, run['run_id']),
          ),
      ]);

  List<Widget> _betweenEvents(Json page) {
    final next = page['next_event'] as Json?, last = page['last_event'] as Json?;
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(color: IqsColors.navy, borderRadius: cardRadius),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(next == null ? 'BETWEEN EVENTS' : 'NEXT EVENT',
                style: context.text.labelSmall?.copyWith(color: context.colors.gold)),
            const SizedBox(height: 4),
            Text(next?['event_name'] as String? ?? 'The next date isn\'t set yet',
                style: context.text.headlineMedium?.copyWith(color: Colors.white)),
            if (next != null)
              Text(date(eventTime(next['event_datetime'])),
                  style: context.text.bodyLarge?.copyWith(color: Colors.white70)),
          ]),
        ),
      ),
      if (last != null) ...[
        SectionTitle(last['event_name'] as String,
            action: 'All results', onAction: () => context.go('/results')),
        _Winners(last['event_id'] as int),
        SectionTitle('Newest photos', action: 'See all', onAction: () => context.go('/tractors')),
        const _PhotoPreview(),
      ],
    ];
  }
}

class _Connection extends StatelessWidget {
  const _Connection(this.connected);
  final bool connected;

  @override
  Widget build(BuildContext context) {
    final color = connected ? context.colors.live : context.colors.muted;
    return Semantics(
      liveRegion: true,
      child: Row(children: [
        Icon(connected ? Icons.circle : Icons.sync, size: connected ? 10 : 16, color: color),
        const SizedBox(width: 6),
        Text(connected ? 'Live' : 'Reconnecting', style: context.text.titleSmall?.copyWith(color: color)),
      ]),
    );
  }
}

/// Nothing is on track: say so, and show how the last run ended.
class _Idle extends StatelessWidget {
  const _Idle(this.page, this.shown, this.trace);
  final Json page;
  final List<String> shown;
  final PullTrace trace;

  @override
  Widget build(BuildContext context) {
    final done = [
      for (final kind in shown)
        if (page['current'][kind] case final Json run when run['state'] == 'COMPLETED') (kind, run),
    ].take(1);
    return Column(children: [
      if (done.isEmpty)
        const Message(
          icon: Icons.sensors_off,
          title: 'Nothing on track right now',
          body: 'The next run shows up here as soon as it starts.',
        ),
      for (final (kind, run) in done)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: RowsCard(children: [
            TeamRow(
              teamId: run['team_id'] as int?,
              name: run['team_name'] as String,
              detail: 'Last run: ${kindNames[kind]!.toLowerCase()}',
              value: switch (kind) {
                // The official distance takes a moment to be saved.
                'pull' when run['distance'] == null && trace.run == run['run_id'] && trace.latest != null =>
                  'About ${trace.latest!.distance.round()} ft',
                'pull' => feet(run['distance'] as num?),
                'durability' => '${run['laps'] ?? 0} laps',
                _ => null,
              },
              photo: Photo.of(run),
              showPhoto: true,
              onTap: () => context.openRun(kind, run['run_id']),
            ),
          ]),
        ),
    ]);
  }
}

class ScheduleRow extends StatelessWidget {
  const ScheduleRow(this.item, {super.key});
  final Json item;

  @override
  Widget build(BuildContext context) => TeamRow(
        teamId: item['team_id'] as int?,
        name: item['name'] as String,
        detail: item['team_name'] as String?,
        value: timeOfDay(eventTime(item['datetime'])),
      );
}

class _Winners extends ConsumerWidget {
  const _Winners(this.eventId);
  final int eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final released = ref.watch(pageProvider('events/$eventId/results/')).value?.map['scores_released'] == true;
    final teams = ref.watch(pageProvider('events/$eventId/teams/')).value;
    if (!released || teams == null) return const SizedBox.shrink();
    final scored = teams.list.where((t) => t['total_score'] != null).take(3);
    return RowsCard(children: [
      for (final (i, team) in scored.indexed)
        TeamRow(
          teamId: team['team_id'] as int,
          name: team['team_name'] as String,
          rank: i + 1,
          value: '${points(team['total_score'] as num)} pts',
          onTap: () => context.push('/teams/${team['team_id']}/events/$eventId'),
        ),
    ]);
  }
}

class _PhotoPreview extends ConsumerWidget {
  const _PhotoPreview();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = ref.watch(pageProvider('photos/newest/?page=1')).value;
    if (page == null) return const SizedBox(height: 160);
    return PhotoStrip(Photo.all((page.map['photos'] as List).take(12).toList()));
  }
}
