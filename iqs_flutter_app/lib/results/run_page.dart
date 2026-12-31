import 'package:material_ui/material_ui.dart' hide Page;

import '../core/format.dart';
import '../core/theme.dart';
import '../data/api.dart';
import '../data/photo.dart';
import '../widgets/api_page.dart';
import '../widgets/common.dart';
import '../widgets/photos.dart';
import '../widgets/run_chart.dart';
import '../widgets/video.dart';

class RunPage extends StatelessWidget {
  const RunPage({super.key, required this.kind, required this.runId});
  final String kind;
  final int runId;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(switch (kind) {
            'pull' => 'Pull',
            'durability' => 'Durability run',
            _ => 'Maneuverability run',
          }),
        ),
        body: ApiPage(
          kind == 'pull' ? 'pulls/$runId/' : '$kind-runs/$runId/',
          slivers: (page) => [SliverList.list(children: _content(context, page.map))],
        ),
      );

  List<Widget> _content(BuildContext context, Json run) {
    final photos = Photo.all(run['photos']);
    final videos = [
      for (final video in (run['videos'] as List? ?? []).cast<Json>())
        if (video['link'] case final String id when id.isNotEmpty) id,
    ];
    final result = switch (kind) {
      _ when run['state'] != 'COMPLETED' => stateLabel(run['state'] as String?),
      'pull' => feet(run['final_distance'] as num?),
      'durability' => '${run['total_laps'] ?? '–'} laps',
      _ => 'Finished',
    };
    return [
      for (final (i, id) in videos.indexed)
        VideoBox(
          key: ValueKey(id),
          videoId: id,
          label: videos.length > 1 ? 'Watch video ${i + 1}' : 'Watch the run',
          photo: photos.firstOrNull,
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 4, 0),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(run['team_name'] as String? ?? '', style: context.text.headlineMedium),
              Text([run['event_name'], run['hook_name']].nonNulls.join(' · '), style: context.text.bodyMedium),
              const SizedBox(height: 12),
              Text(result, style: context.text.displaySmall?.copyWith(fontFeatures: steadyDigits)),
              if (run['top_speed'] case final num speed when speed > 0)
                Text('Top speed ${speed.toStringAsFixed(1)} mph', style: context.text.bodyMedium),
            ]),
          ),
          if (run['team_id'] case final int team) FavoriteButton(team),
        ]),
      ),
      _Charts(kind: kind, data: run['chart_data'] as Json? ?? const {}),
      if (photos.isNotEmpty) ...[const SectionTitle('Photos'), PhotoStrip(photos)],
      const SizedBox(height: 24),
      RowsCard(children: [
        if (run['team_id'] != null)
          ListTile(
            leading: const Icon(Icons.groups_outlined),
            title: Text(run['team_name'] as String? ?? 'Team'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.openTeam(run['team_id']),
          ),
        if (run['tractor_id'] != null)
          ListTile(
            leading: const Icon(Icons.agriculture_outlined),
            title: Text(run['tractor_name'] as String? ?? 'Tractor'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.openTractor(run['tractor_id']),
          ),
      ]),
    ];
  }
}

class _Charts extends StatefulWidget {
  const _Charts({required this.kind, required this.data});
  final String kind;
  final Json data;

  @override
  State<_Charts> createState() => _ChartsState();
}

class _ChartsState extends State<_Charts> {
  bool _byTime = false;

  List<double> _list(String name) =>
      [for (final v in widget.data[name] as List? ?? const []) (v as num? ?? 0).toDouble()];

  @override
  Widget build(BuildContext context) {
    final pull = widget.kind == 'pull';
    final speeds = _list('speeds');
    final lines = [
      if (pull) ChartLine('Force', 'lb', _list('forces')),
      ChartLine('Speed', 'mph', speeds, digits: 1),
      if (!pull) ...[
        ChartLine('Power', 'hp', _list('powers'), digits: 1),
        ChartLine('Pressure', 'psi', _list('pressures')),
      ],
    ];
    final x = _list(!pull ? 'laps' : _byTime ? 'times' : 'distances');
    final drawn = [for (final line in lines) if (line.values.length == x.length) line];
    if (x.length < 2 || drawn.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (pull)
          Choices(
            options: const {false: 'By distance', true: 'By time'},
            selected: _byTime,
            onSelected: (time) => setState(() => _byTime = time),
          ),
        RowsCard(children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: RunChart(x: x, xUnit: !pull ? 'laps' : _byTime ? 's' : 'ft', lines: drawn),
          ),
        ]),
      ]),
    );
  }
}
