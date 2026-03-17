import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../shared/api/providers.dart';
import '../../shared/widgets/photo_gallery.dart';
import '../../core/config.dart';
import '../../core/theme.dart';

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
        final rawPhotos = (team['photos'] as List?) ?? [];
        final photos = rawPhotos
            .map((p) => p as Map<String, dynamic>)
            .map((p) => {
                  'link': AppConfig.resolvePhotoUrl(p['photo_path'] as String? ?? p['link'] as String?),
                  'caption': p['caption'] ?? '',
                })
            .toList();
        final eventHistory = (team['event_history'] as List?) ?? [];

        return Scaffold(
          appBar: AppBar(title: Text(nickname ?? name as String)),
          body: ListView(
            padding: const EdgeInsets.only(bottom: 16),
            children: [
              // Hero / basic info
              Card(
                margin:
                    const EdgeInsets.fromLTRB(12, 12, 12, 6),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name as String,
                          style:
                              Theme.of(context).textTheme.headlineSmall),
                      if (nickname != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text('"$nickname"',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                      color: IqsTheme.primary)),
                        ),
                      const SizedBox(height: 8),
                      Text(
                        '#${team['team_number'] ?? ''}'
                        '  ${team['team_abbreviation'] ?? ''}',
                        style: const TextStyle(color: IqsTheme.muted),
                      ),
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
                        Text('About',
                            style:
                                Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        Text(bio,
                            style: const TextStyle(
                                color: IqsTheme.muted, height: 1.5)),
                      ],
                    ),
                  ),
                ),

              // Photos
              if (photos.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                  child: Text(
                    'PHOTOS',
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(
                            color: IqsTheme.muted, letterSpacing: 1.2),
                  ),
                ),
                PhotoGallery(photos: photos),
              ],

              // Social links
              if (info.entries.any((e) =>
                  e.key != 'bio' &&
                  e.key != 'nickname' &&
                  e.value != null))
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Links',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium),
                        const SizedBox(height: 8),
                        ...info.entries
                            .where((e) =>
                                e.key != 'bio' &&
                                e.key != 'nickname' &&
                                e.value != null)
                            .map((e) => ListTile(
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  leading: Icon(_socialIcon(e.key),
                                      color: IqsTheme.primary),
                                  title: Text(e.key[0].toUpperCase() +
                                      e.key.substring(1)),
                                  subtitle: Text(e.value.toString(),
                                      maxLines: 1,
                                      overflow:
                                          TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          color: IqsTheme.muted)),
                                  onTap: () =>
                                      _openUrl(e.value.toString()),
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
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium),
                        const SizedBox(height: 8),
                        ...eventHistory.map((eh) {
                          final m = eh as Map<String, dynamic>;
                          return ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text(m['event_name'] ?? ''),
                            trailing: m['total_score'] != null
                                ? Text(
                                    '${m['total_score']} pts',
                                    style: TextStyle(
                                        color: IqsTheme.primary),
                                  )
                                : const Text('-'),
                            onTap: () => context.push(
                                '/team-events/${m['event_id']}/$teamId'),
                          );
                        }),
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
      case 'instagram':
        return Icons.camera_alt;
      case 'facebook':
        return Icons.facebook;
      case 'youtube':
        return Icons.play_circle;
      case 'linkedin':
        return Icons.work;
      case 'website':
        return Icons.language;
      default:
        return Icons.link;
    }
  }

  static void _openUrl(String url) {
    if (!url.startsWith('http')) url = 'https://$url';
    launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }
}
