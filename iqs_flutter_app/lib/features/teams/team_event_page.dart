import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../shared/api/providers.dart';
import '../../shared/models/models.dart';
import '../../shared/widgets/photo_gallery.dart';
import '../../core/config.dart';

final _teamEventProvider =
    FutureProvider.family<Map<String, dynamic>, ({int eventId, int teamId})>(
        (ref, args) {
  return ref.watch(apiClientProvider).getTeamEventDetail(args.eventId, args.teamId);
});

class TeamEventPage extends ConsumerWidget {
  const TeamEventPage({super.key, required this.eventId, required this.teamId});
  final int eventId;
  final int teamId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = (eventId: eventId, teamId: teamId);
    final async = ref.watch(_teamEventProvider(key));

    return async.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Team at Event')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: const Text('Team at Event')),
        body: Center(child: Text('Error: $e')),
      ),
      data: (data) {
        final teamData = data['team'] as Map<String, dynamic>?;
        final eventData = data['event'] as Map<String, dynamic>?;
        final eventTeam = data['event_team'] as Map<String, dynamic>?;
        final pulls = (data['pulls'] as List?) ?? [];
        final durRuns = (data['durability_runs'] as List?) ?? [];
        final manRuns = (data['maneuverability_runs'] as List?) ?? [];
        final photos = ((data['photos'] as List?) ?? [])
            .map((p) => p as Map<String, dynamic>)
            .map((p) => {
                  'link': AppConfig.resolvePhotoUrl(
                      p['photo_path'] as String? ?? p['link'] as String?),
                  'caption': p['caption'] ?? '',
                })
            .toList();

        final teamName = teamData?['team_name'] ?? 'Team';
        final eventName = eventData?['event_name'] ?? 'Event';
        final score = eventTeam?['total_score'];

        return Scaffold(
          appBar: AppBar(title: Text('$teamName')),
          body: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(eventName as String,
                          style: Theme.of(context).textTheme.titleMedium),
                      if (score != null)
                        Text('Total Score: $score pts',
                            style: Theme.of(context).textTheme.headlineSmall),
                    ],
                  ),
                ),
              ),

              // Pulls
              if (pulls.isNotEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Pulls', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        ...pulls.map((p) {
                          final ps = PullSummary.fromJson(p as Map<String, dynamic>);
                          return ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text(ps.hookName ?? 'Pull ${ps.pullId}'),
                            trailing: Text('${ps.finalDistance?.toStringAsFixed(2) ?? '-'} ft'),
                            onTap: () => context.push('/pulls/${ps.pullId}'),
                          );
                        }),
                      ],
                    ),
                  ),
                ),

              // Durability
              if (durRuns.isNotEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Durability', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        ...durRuns.map((r) {
                          final run = DurabilityRunSummary.fromJson(r as Map<String, dynamic>);
                          return ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text('Run ${run.runOrder ?? ''}'),
                            subtitle: Text(run.state ?? ''),
                            trailing: Text('${run.totalLaps ?? 0} laps'),
                            onTap: () => context.push('/durability-runs/${run.runId}'),
                          );
                        }),
                      ],
                    ),
                  ),
                ),

              // Maneuverability
              if (manRuns.isNotEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Maneuverability', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        ...manRuns.map((r) {
                          final run = ManeuverabilityRunSummary.fromJson(r as Map<String, dynamic>);
                          return ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text('Run ${run.runOrder ?? ''}'),
                            subtitle: Text(run.state ?? ''),
                          );
                        }),
                      ],
                    ),
                  ),
                ),

              // Photos
              if (photos.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
                  child: Text('Photos',
                      style: Theme.of(context).textTheme.titleMedium),
                ),
                PhotoGallery(photos: photos),
              ],
            ],
          ),
        );
      },
    );
  }
}
