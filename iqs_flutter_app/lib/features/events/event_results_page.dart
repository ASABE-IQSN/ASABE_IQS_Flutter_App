import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/api/providers.dart';

class EventResultsPage extends ConsumerWidget {
  const EventResultsPage({super.key, required this.eventId});
  final int eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resultsAsync = ref.watch(eventResultsProvider(eventId));

    return Scaffold(
      appBar: AppBar(title: const Text('Scoring Results')),
      body: resultsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (data) {
          final categories = (data['categories'] as List?) ?? [];
          if (categories.isEmpty) {
            return const Center(child: Text('No results released yet'));
          }
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: categories.length,
            itemBuilder: (context, i) {
              final cat = categories[i] as Map<String, dynamic>;
              final name = cat['category_name'] ?? 'Category';
              final maxPts = cat['max_points'];
              final subcats = (cat['subcategories'] as List?) ?? [];
              return Card(
                child: ExpansionTile(
                  title: Text('$name ($maxPts pts)'),
                  children: subcats.map((sc) {
                    final scMap = sc as Map<String, dynamic>;
                    return ListTile(
                      dense: true,
                      title: Text(scMap['subcategory_name'] ?? ''),
                      trailing: Text('${scMap['max_points']} pts'),
                    );
                  }).toList(),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
