import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../shared/api/providers.dart';

class TeamDetailPage extends ConsumerWidget {
  const TeamDetailPage({super.key, required this.teamId});
  final int teamId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(teamDetailProvider(teamId));

    return detailAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Team')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: const Text('Team')),
        body: Center(child: Text('Error: $e')),
      ),
      data: (team) {
        final name = team['team_name'] ?? 'Team';
        final info = (team['info'] as Map<String, dynamic>?) ?? {};
        final nickname = info['nickname'] as String?;
        final bio = info['bio'] as String?;
        final photos = (team['photos'] as List?) ?? [];
        final eventHistory = (team['event_history'] as List?) ?? [];

        return Scaffold(
          appBar: AppBar(title: Text(nickname ?? name as String)),
          body: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              // Hero / basic info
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
                      Text('#${team['team_number'] ?? ''} ${team['team_abbreviation'] ?? ''}'),
                    ],
                  ),
                ),
              ),

              // Bio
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

              // Social links
              if (info.entries.any((e) =>
                  e.key != 'bio' && e.key != 'nickname' && e.value != null))
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Links', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        ...info.entries
                            .where((e) => e.key != 'bio' && e.key != 'nickname' && e.value != null)
                            .map((e) => ListTile(
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  leading: Icon(_socialIcon(e.key)),
                                  title: Text(e.key[0].toUpperCase() + e.key.substring(1)),
                                  subtitle: Text(e.value.toString(), maxLines: 1, overflow: TextOverflow.ellipsis),
                                  onTap: () => _openUrl(e.value.toString()),
                                )),
                      ],
                    ),
                  ),
                ),

              // Event history
              if (eventHistory.isNotEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Event History',
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        ...eventHistory.map((eh) {
                          final m = eh as Map<String, dynamic>;
                          return ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text(m['event_name'] ?? ''),
                            trailing: Text('${m['total_score'] ?? '-'} pts'),
                            onTap: () => context.push(
                                '/team-events/${m['event_id']}/$teamId'),
                          );
                        }),
                      ],
                    ),
                  ),
                ),

              // Photos
              if (photos.isNotEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Photos (${photos.length})',
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        Text('${photos.length} photos available'),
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

  static IconData _socialIcon(String key) {
    switch (key) {
      case 'instagram': return Icons.camera_alt;
      case 'facebook': return Icons.facebook;
      case 'youtube': return Icons.play_circle;
      case 'linkedin': return Icons.work;
      case 'website': return Icons.language;
      default: return Icons.link;
    }
  }

  static void _openUrl(String url) {
    if (!url.startsWith('http')) url = 'https://$url';
    launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }
}
