import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../shared/api/providers.dart';
import '../../shared/models/models.dart';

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
                    title: Text(t.displayName),
                    subtitle: Text(
                      '${t.originalTeamName ?? 'Unknown team'} - ${t.year ?? ''}',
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
