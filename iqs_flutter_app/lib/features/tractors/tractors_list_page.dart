import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../shared/api/providers.dart';
import '../../shared/models/models.dart';
import '../../core/config.dart';
import '../../core/theme.dart';

class TractorsListPage extends ConsumerWidget {
  const TractorsListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tractorsAsync = ref.watch(tractorsListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Tractors')),
      body: tractorsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (tractors) {
          final list = List<TractorSummary>.from(tractors);
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(tractorsListProvider),
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: list.length,
              itemBuilder: (context, i) {
                final t = list[i];
                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    leading: _TractorAvatar(photoUrl: AppConfig.resolvePhotoUrl(t.primaryPhotoUrl)),
                    title: Text(t.displayName),
                    subtitle: Text(
                      '${t.originalTeamName ?? 'Unknown team'}'
                      '${t.year != null ? ' · ${t.year}' : ''}',
                      style: const TextStyle(
                          color: IqsTheme.muted, fontSize: 13),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/tractors/${t.tractorId}'),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _TractorAvatar extends StatelessWidget {
  const _TractorAvatar({required this.photoUrl});
  final String photoUrl;

  @override
  Widget build(BuildContext context) {
    if (photoUrl.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: CachedNetworkImage(
          imageUrl: photoUrl,
          width: 52,
          height: 52,
          fit: BoxFit.cover,
          placeholder: (ctx, imgUrl) => _placeholder(),
          errorWidget: (ctx, imgUrl, err) => _placeholder(),
        ),
      );
    }
    return _placeholder();
  }

  Widget _placeholder() {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: IqsTheme.surfaceCard,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: IqsTheme.border),
      ),
      child: const Icon(Icons.agriculture,
          color: IqsTheme.muted, size: 24),
    );
  }
}
