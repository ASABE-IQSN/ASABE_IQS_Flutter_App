import 'package:material_ui/material_ui.dart' hide Page;

import '../core/format.dart';
import '../core/theme.dart';
import '../data/api.dart';
import '../data/photo.dart';
import '../live/live_page.dart';
import '../tractors/tractor_page.dart';
import '../widgets/api_page.dart';
import '../widgets/common.dart';

class TeamEventPage extends StatelessWidget {
  const TeamEventPage({super.key, required this.teamId, required this.eventId});
  final int teamId, eventId;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Team results'), actions: [FavoriteButton(teamId)]),
        body: ApiPage('team-events/$eventId/$teamId/', slivers: (page) => _content(context, page.map)),
      );

  List<Widget> _content(BuildContext context, Json page) {
    final photos = Photo.all(page['photos']);
    final score = page['event_team']['total_score'] as num?;
    final schedule = (page['schedule_items'] as List? ?? []).cast<Json>();
    Widget runs(String title, String field, String kind, String Function(Json) result) {
      final rows = (page[field] as List? ?? []).cast<Json>();
      if (rows.isEmpty) return const SizedBox.shrink();
      return Column(children: [
        SectionTitle(title),
        RowsCard(children: [
          for (final run in rows)
            ListTile(
              title: Text(run['hook_name'] as String? ?? run['tractor_name'] as String? ?? title),
              subtitle: run['hook_name'] != null && run['tractor_name'] != null
                  ? Text(run['tractor_name'] as String)
                  : null,
              trailing: Text(run['state'] == 'COMPLETED' ? result(run) : stateLabel(run['state'] as String?),
                  style: context.text.titleMedium?.copyWith(fontFeatures: steadyDigits)),
              onTap: () => context.openRun(kind, run['${kind}_id'] ?? run['${kind}_run_id']),
            ),
        ]),
      ]);
    }

    return [
      SliverList.list(children: [
        if (photos.isNotEmpty) HeroPhoto(photos),
        InkWell(
          onTap: () => context.openTeam(teamId),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(page['team']['team_name'] as String, style: context.text.headlineMedium),
              Text(page['event']['event_name'] as String, style: context.text.bodyMedium),
              if (score != null) ...[
                const SizedBox(height: 12),
                Text('${points(score)} points', style: context.text.displaySmall),
              ],
            ]),
          ),
        ),
        runs('Pulls', 'pulls', 'pull', (r) => feet(r['final_distance'] as num?)),
        runs('Durability', 'durability_runs', 'durability', (r) => '${r['total_laps'] ?? '–'} laps'),
        runs('Maneuverability', 'maneuverability_runs', 'maneuverability', (_) => 'Finished'),
        if (schedule.isNotEmpty) ...[
          const SectionTitle('Schedule'),
          RowsCard(children: [for (final item in schedule) ScheduleRow(item)]),
        ],
        if (photos.length > 1) const SectionTitle('Photos'),
      ]),
      if (photos.length > 1) PhotoGrid(photos),
    ];
  }
}
