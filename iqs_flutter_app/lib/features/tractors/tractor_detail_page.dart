import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../shared/api/providers.dart';
import '../../shared/widgets/photo_gallery.dart';
import '../../core/config.dart';
import '../../core/theme.dart';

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
        final rawMedia = (tractor['media'] as List?) ?? [];
        final photoUrl = AppConfig.resolvePhotoUrl(tractor['primary_photo_url'] as String?);
        final media = rawMedia
            .map((m) => m as Map<String, dynamic>)
            .toList();

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              // Hero image app bar
              SliverAppBar(
                expandedHeight: photoUrl.isNotEmpty ? 260 : 0,
                pinned: true,
                title: Text(nickname ?? name as String),
                backgroundColor: IqsTheme.background,
                surfaceTintColor: Colors.transparent,
                flexibleSpace: photoUrl.isNotEmpty
                    ? FlexibleSpaceBar(
                        background: CachedNetworkImage(
                          imageUrl: photoUrl,
                          fit: BoxFit.cover,
                          placeholder: (ctx, imgUrl) => Container(
                            color: IqsTheme.surface,
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          ),
                          errorWidget: (ctx, imgUrl, err) =>
                              Container(color: IqsTheme.surface),
                        ),
                      )
                    : null,
              ),

              SliverList(
                delegate: SliverChildListDelegate([
                  // Basic info card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name as String,
                              style:
                                  Theme.of(context).textTheme.headlineSmall),
                          if (nickname != null)
                            Text('"$nickname"',
                                style:
                                    Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 8),
                          _InfoRow(
                              label: 'Year',
                              value: '${tractor['year'] ?? 'N/A'}'),
                          if (tractor['original_team'] != null)
                            _InfoRow(
                                label: 'Built by',
                                value: tractor['original_team']
                                    ['team_name']),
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
                            Text('About',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium),
                            const SizedBox(height: 8),
                            Text(bio,
                                style: TextStyle(
                                    color: IqsTheme.muted, height: 1.5)),
                          ],
                        ),
                      ),
                    ),

                  // Photo gallery
                  if (media.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                      child: Text(
                        'PHOTOS',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: IqsTheme.muted,
                              letterSpacing: 1.2,
                            ),
                      ),
                    ),
                    PhotoGallery(photos: media),
                  ],

                  if (usages.isNotEmpty)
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
                            ...usages.map((u) {
                              final m = u as Map<String, dynamic>;
                              return ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                title: Text(m['event_name'] ?? ''),
                                subtitle: Text(m['team_name'] ?? ''),
                                trailing:
                                    Text('${m['year'] ?? ''}'),
                                onTap: () {
                                  if (m['event_id'] != null &&
                                      m['team_id'] != null) {
                                    context.push(
                                        '/team-events/${m['event_id']}/${m['team_id']}');
                                  }
                                },
                              );
                            }),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 16),
                ]),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Text('$label: ',
              style: const TextStyle(color: IqsTheme.muted, fontSize: 13)),
          Text(value, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}
