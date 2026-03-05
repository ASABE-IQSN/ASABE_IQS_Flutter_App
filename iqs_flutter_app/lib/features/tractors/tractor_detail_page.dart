import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../shared/api/providers.dart';

class TractorDetailPage extends ConsumerWidget {
  const TractorDetailPage({super.key, required this.tractorId});
  final int tractorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(tractorDetailProvider(tractorId));

    return detailAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Tractor')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: const Text('Tractor')),
        body: Center(child: Text('Error: $e')),
      ),
      data: (tractor) {
        final name = tractor['tractor_name'] ?? 'Tractor';
        final info = (tractor['info'] as Map<String, dynamic>?) ?? {};
        final nickname = info['nickname'] as String?;
        final bio = info['bio'] as String?;
        final usages = (tractor['usages'] as List?) ?? [];
        final media = (tractor['media'] as List?) ?? [];

        return Scaffold(
          appBar: AppBar(title: Text(nickname ?? name as String)),
          body: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name as String,
                          style: Theme.of(context).textTheme.headlineSmall),
                      if (nickname != null)
                        Text('"$nickname"',
                            style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text('Year: ${tractor['year'] ?? 'N/A'}'),
                      if (tractor['original_team'] != null)
                        Text('Original Team: ${tractor['original_team']['team_name']}'),
                    ],
                  ),
                ),
              ),

              if (bio != null && bio.isNotEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('About', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        Text(bio),
                      ],
                    ),
                  ),
                ),

              if (usages.isNotEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Event History',
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        ...usages.map((u) {
                          final m = u as Map<String, dynamic>;
                          return ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text(m['event_name'] ?? ''),
                            subtitle: Text(m['team_name'] ?? ''),
                            trailing: Text('${m['year'] ?? ''}'),
                            onTap: () {
                              if (m['event_id'] != null && m['team_id'] != null) {
                                context.push('/team-events/${m['event_id']}/${m['team_id']}');
                              }
                            },
                          );
                        }),
                      ],
                    ),
                  ),
                ),

              if (media.isNotEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Media (${media.length})',
                            style: Theme.of(context).textTheme.titleMedium),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
