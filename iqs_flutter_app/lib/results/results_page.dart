import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../data/api.dart';
import '../widgets/api_page.dart';
import '../widgets/common.dart';

enum Kind {
  pull('Pulls', 'pulls'),
  durability('Durability', 'durability'),
  maneuverability('Maneuverability', 'maneuverability'),
  scores('Scores', 'results');

  const Kind(this.label, this.path);
  final String label, path;
}

class ResultsPage extends ConsumerStatefulWidget {
  const ResultsPage({super.key, required this.scroll});
  final ScrollController scroll;

  @override
  ConsumerState<ResultsPage> createState() => _ResultsPageState();
}

class _ResultsPageState extends ConsumerState<ResultsPage> {
  int? _event;
  int? _hook;
  Kind _kind = Kind.pull;

  @override
  Widget build(BuildContext context) {
    final events = ref.watch(pageProvider('events/')).value?.list;
    if (events == null || events.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Results')),
        body: ApiPage('events/',
            slivers: (_) => const [SliverToBoxAdapter(child: Message(icon: Icons.event_outlined, title: 'No events yet'))]),
      );
    }
    final event = events.where((e) => e['event_id'] == _event).firstOrNull ?? _first(events);
    final id = event['event_id'] as int;
    return Scaffold(
      appBar: AppBar(
        title: InkWell(
          onTap: () => _pickEvent(events, id),
          borderRadius: cardRadius,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Flexible(child: Text(event['event_name'] as String, overflow: TextOverflow.ellipsis)),
              const Icon(Icons.expand_more, semanticLabel: 'Choose an event'),
            ]),
          ),
        ),
      ),
      body: Column(children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Choices(
            options: {for (final kind in Kind.values) kind: kind.label},
            selected: _kind,
            onSelected: (kind) => setState(() => _kind = kind),
          ),
        ),
        Expanded(
          child: ApiPage(
            key: ValueKey((id, _kind)),
            'events/$id/${_kind.path}/',
            controller: widget.scroll,
            slivers: (page) => switch (_kind) {
              Kind.pull => _pulls(page.list),
              Kind.durability => _durability(page.list),
              Kind.maneuverability => _maneuverability(page.list),
              Kind.scores => _scores(page.map, id),
            },
          ),
        ),
      ]),
    );
  }

  /// The event going on now, or else the last one that has started.
  Json _first(List<Json> events) =>
      events.where((e) => e['event_active'] == true).firstOrNull ??
      events.where((e) => eventTime(e['event_datetime'])?.isBefore(DateTime.now()) ?? false).firstOrNull ??
      events.first;

  Future<void> _pickEvent(List<Json> events, int current) async {
    final picked = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      useRootNavigator: true,
      builder: (context) => SafeArea(
        child: ListView(shrinkWrap: true, children: [
          for (final event in events)
            ListTile(
              title: Text(event['event_name'] as String),
              subtitle: Text(date(eventTime(event['event_datetime']))),
              trailing: event['event_id'] == current ? const Icon(Icons.check) : null,
              onTap: () => Navigator.pop(context, event['event_id'] as int),
            ),
        ]),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _event = picked;
      _hook = null;
    });
  }

  Widget _rows(List<Widget> rows) => SliverList.builder(
        itemCount: rows.length,
        itemBuilder: (context, i) => DecoratedBox(
          decoration: BoxDecoration(
            color: context.colors.card,
            border: Border(bottom: BorderSide(color: context.colors.line)),
          ),
          child: Material(type: MaterialType.transparency, child: rows[i]),
        ),
      );

  Widget _row(Json run, String kind, {int? rank, String? value, bool tractor = true}) => TeamRow(
        teamId: run['team_id'] as int?,
        name: run['team_name'] as String? ?? '',
        rank: rank,
        value: value,
        detail: tractor ? run['tractor_name'] as String? : null,
        onTap: () => context.openRun(kind, run['${kind}_id'] ?? run['${kind}_run_id']),
      );

  /// Finished runs first, then what is left to run, then those that didn't.
  List<Widget> _byState(List<Json> runs, String kind, List<Widget> Function(List<Json> done) finished) {
    int order(Json run) => run['run_order'] as int? ?? 9999;
    final done = runs.where((r) => r['state'] == 'COMPLETED').toList();
    final out = runs.where((r) => r['state'] == 'DNC').toList();
    final left = runs.where((r) => !done.contains(r) && !out.contains(r)).toList()
      ..sort((a, b) => order(a).compareTo(order(b)));
    return [
      if (runs.isEmpty)
        const SliverToBoxAdapter(child: Message(icon: Icons.leaderboard_outlined, title: 'No runs yet')),
      if (done.isNotEmpty) ...finished(done),
      if (left.isNotEmpty) ...[
        SliverToBoxAdapter(child: SectionTitle('Still to run (${left.length})')),
        _rows([
          for (final run in left)
            _row(run, kind, value: run['state'] == 'SCHEDULED' ? '' : stateLabel(run['state'] as String?)),
        ]),
      ],
      if (out.isNotEmpty) ...[
        const SliverToBoxAdapter(child: SectionTitle('Did not compete')),
        _rows([for (final run in out) _row(run, kind)]),
      ],
    ];
  }

  List<Widget> _pulls(List<Json> hooks) {
    if (hooks.isEmpty) return _byState(const [], 'pull', (_) => const []);
    final hook = hooks.where((h) => h['hook_id'] == _hook).firstOrNull ??
        // The hook being pulled now: the last one with a finished pull.
        hooks.where((h) => (h['pulls'] as List).any((p) => p['state'] == 'COMPLETED')).lastOrNull ??
        hooks.first;
    return [
      if (hooks.length > 1)
        SliverToBoxAdapter(
          child: Align(
            alignment: Alignment.centerLeft,
            child: Choices(
              options: {for (final h in hooks) h['hook_id'] as int: h['hook_name'] as String? ?? 'Hook'},
              selected: hook['hook_id'] as int,
              onSelected: (id) => setState(() => _hook = id),
            ),
          ),
        ),
      ..._byState((hook['pulls'] as List).cast<Json>(), 'pull', (done) {
        num distance(Json run) => run['final_distance'] as num? ?? -1;
        done.sort((a, b) => distance(b).compareTo(distance(a)));
        return [
          _rows([
            for (final (i, run) in done.indexed)
              _row(run, 'pull', rank: i + 1, value: feet(run['final_distance'] as num?)),
          ]),
        ];
      }),
    ];
  }

  List<Widget> _durability(List<Json> runs) => _byState(runs, 'durability', (done) {
        num laps(Json run) => run['total_laps'] as num? ?? -1;
        done.sort((a, b) => laps(b).compareTo(laps(a)));
        return [
          _rows([
            for (final (i, run) in done.indexed)
              _row(run, 'durability',
                  rank: run['rank'] as int? ?? i + 1, value: '${run['total_laps'] ?? '–'} laps'),
          ]),
        ];
      });

  /// These are judged, so there is nothing to rank until the scores are out.
  List<Widget> _maneuverability(List<Json> runs) => _byState(
      runs, 'maneuverability', (done) => [_rows([for (final run in done) _row(run, 'maneuverability', value: 'Finished')])]);

  List<Widget> _scores(Json results, int event) {
    final categories = (results['categories'] as List? ?? []).cast<Json>();
    // A website from before this field existed doesn't say, so show nothing early.
    if (results['scores_released'] != true) {
      return const [
        SliverToBoxAdapter(
          child: Message(
            icon: Icons.lock_clock_outlined,
            title: "Scores aren't out yet",
            body: 'They show up here once the judges release them.',
          ),
        ),
      ];
    }
    return [_Totals(event), for (final category in categories) SliverToBoxAdapter(child: _Category(category))];
  }
}

class _Totals extends ConsumerWidget {
  const _Totals(this.event);
  final int event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teams = ref.watch(pageProvider('events/$event/teams/')).value?.list ?? const [];
    final classes = <String, List<Json>>{};
    for (final team in teams.where((t) => t['total_score'] != null)) {
      (classes[(team['team_class'] as Json?)?['name'] as String? ?? 'Overall'] ??= []).add(team);
    }
    return SliverList.list(children: [
      for (final MapEntry(key: name, value: teams) in classes.entries) ...[
        SectionTitle(name),
        RowsCard(children: [
          for (final (i, team)
              in (teams..sort((a, b) => (b['total_score'] as num).compareTo(a['total_score'] as num))).indexed)
            TeamRow(
              teamId: team['team_id'] as int,
              name: team['team_name'] as String,
              rank: i + 1,
              value: points(team['total_score'] as num),
              onTap: () => context.push('/teams/${team['team_id']}/events/$event'),
            ),
        ]),
      ],
      const SectionTitle('By category'),
    ]);
  }
}

class _Category extends StatelessWidget {
  const _Category(this.category);
  final Json category;

  @override
  Widget build(BuildContext context) {
    final scores = (category['scores'] as List? ?? []).cast<Json>().toList()
      ..sort((a, b) => (b['score'] as num? ?? -1).compareTo(a['score'] as num? ?? -1));
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RowsCard(children: [
        ExpansionTile(
          shape: const Border(),
          title: Text(category['category_name'] as String, style: context.text.titleMedium),
          subtitle: category['max_points'] == null ? null : Text('Out of ${points(category['max_points'] as num)}'),
          children: [
            for (final (i, score) in scores.indexed)
              TeamRow(
                teamId: score['team_id'] as int?,
                name: score['team_name'] as String,
                rank: i + 1,
                value: points(score['score'] as num?),
                onTap: () => context.openTeam(score['team_id']),
              ),
          ],
        ),
      ]),
    );
  }
}
