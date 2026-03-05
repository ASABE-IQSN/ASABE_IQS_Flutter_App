import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../shared/api/providers.dart';
import '../../shared/models/models.dart';

class TeamsListPage extends ConsumerWidget {
  const TeamsListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teamsAsync = ref.watch(teamsListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Teams')),
      body: teamsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (groups) {
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(teamsListProvider),
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: groups.length,
              itemBuilder: (context, i) {
                final group = groups[i];
                final className = group['name'] ?? 'Unknown';
                final teams = (group['teams'] as List?) ?? [];

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                      child: Text(className as String,
                          style: Theme.of(context).textTheme.titleMedium),
                    ),
                    ...teams.map((t) {
                      final team = TeamSummary.fromJson(t as Map<String, dynamic>);
                      return Card(
                        child: ListTile(
                          title: Text(team.nickname ?? team.teamName),
                          subtitle: Text('#${team.teamNumber ?? ''}  ${team.teamAbbreviation ?? ''}'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context.push('/teams/${team.teamId}'),
                        ),
                      );
                    }),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}
