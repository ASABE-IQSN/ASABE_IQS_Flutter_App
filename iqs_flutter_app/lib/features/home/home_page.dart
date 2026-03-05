import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../shared/api/providers.dart';
import '../../shared/models/models.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = ref.watch(eventsListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('QuarterScale')),
      body: eventsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error loading events:\n$e')),
        data: (events) {
          final sorted = List<EventSummary>.from(events)
            ..sort((a, b) {
              // Active first, then by date descending
              if (a.eventActive && !b.eventActive) return -1;
              if (!a.eventActive && b.eventActive) return 1;
              final da = a.eventDatetime ?? DateTime(1900);
              final db = b.eventDatetime ?? DateTime(1900);
              return db.compareTo(da);
            });

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(eventsListProvider),
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: sorted.length,
              itemBuilder: (context, i) {
                final ev = sorted[i];
                final dateStr = ev.eventDatetime != null
                    ? DateFormat.yMMMd().format(ev.eventDatetime!)
                    : 'No date';

                return Card(
                  child: ListTile(
                    leading: ev.eventActive
                        ? const Icon(Icons.circle, color: Colors.green, size: 14)
                        : const Icon(Icons.circle_outlined, size: 14),
                    title: Text(ev.eventName),
                    subtitle: Text(dateStr),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/events/${ev.eventId}'),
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
