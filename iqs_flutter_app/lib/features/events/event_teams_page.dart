import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'events_models.dart';
import 'events_providers.dart';

class EventTeamsPage extends ConsumerWidget {
  const EventTeamsPage({super.key, required this.eventId});
  final int eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncEventTeams = ref.watch(eventTeamsRawProvider(eventId));
    final asyncTeams = ref.watch(teamsListProvider);

    return Scaffold(
      appBar: AppBar(title: Text('Teams • Event $eventId')),
      body: asyncEventTeams.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Padding(
          padding: const EdgeInsets.all(16),
          child: Text('Failed to load event teams:\n$e'),
        ),
        data: (eventTeams) {
          return asyncTeams.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, st) => Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Failed to load teams:\n$e'),
            ),
            data: (teams) {
              final teamById = {for (final t in teams) t.teamId: t};

              final rows = eventTeams.map((et) {
                final team = teamById[et.teamId];
                return _EventTeamRow(eventTeam: et, team: team);
              }).toList();

              // Sort: ranked first, then by score desc (if present), then name
              rows.sort((a, b) {
                final ar = a.eventTeam.rank;
                final br = b.eventTeam.rank;
                if (ar != null && br != null) return ar.compareTo(br);
                if (ar != null) return -1;
                if (br != null) return 1;

                final as = a.eventTeam.totalScore ?? -1;
                final bs = b.eventTeam.totalScore ?? -1;
                final sc = bs.compareTo(as);
                if (sc != 0) return sc;

                final an = (a.team?.teamName ?? '').toLowerCase();
                final bn = (b.team?.teamName ?? '').toLowerCase();
                return an.compareTo(bn);
              });

              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: rows.length,
                itemBuilder: (context, i) {
                  final r = rows[i];
                  final t = r.team;

                  final title = t?.teamName ?? 'Team ${r.eventTeam.teamId}';
                  final subtitleBits = <String>[];
                  if (t?.teamNumber != null) subtitleBits.add('#${t!.teamNumber}');
                  if (t?.teamAbbreviation != null) subtitleBits.add(t!.teamAbbreviation!);

                  final trailingBits = <String>[];
                  if (r.eventTeam.rank != null) trailingBits.add('Rank ${r.eventTeam.rank}');
                  if (r.eventTeam.totalScore != null) trailingBits.add('Score ${r.eventTeam.totalScore}');

                  return Card(
                    child: ListTile(
                      title: Text(title),
                      subtitle: subtitleBits.isEmpty ? null : Text(subtitleBits.join(' • ')),
                      trailing: trailingBits.isEmpty
                          ? null
                          : Text(
                              trailingBits.join('\n'),
                              textAlign: TextAlign.right,
                            ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _EventTeamRow {
  _EventTeamRow({required this.eventTeam, required this.team});
  final EventTeamEntry eventTeam;
  final TeamSummary? team;
}
