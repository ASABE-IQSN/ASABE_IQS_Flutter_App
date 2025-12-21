import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'events_providers.dart';

class EventsListPage extends ConsumerWidget {
  const EventsListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncEvents = ref.watch(eventsListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('QuarterScale')),
      body: asyncEvents.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Padding(
          padding: const EdgeInsets.all(16),
          child: Text('Failed to load events:\n$e'),
        ),
        data: (events) {
          // Active events first, then newest-ish
          events.sort((a, b) {
            final activeCmp = b.eventActive.compareTo(a.eventActive);
            if (activeCmp != 0) return activeCmp;
            final ad = a.eventDateTime ?? DateTime(1900);
            final bd = b.eventDateTime ?? DateTime(1900);
            return bd.compareTo(ad);
          });

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: events.length,
            itemBuilder: (context, i) {
              final ev = events[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    title: Text(ev.eventName, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(ev.eventDateTime?.toLocal().toString() ?? 'Date unknown'),
                    leading: Icon(ev.eventActive == 1 ? Icons.circle : Icons.circle_outlined,
                        color: ev.eventActive == 1 ? Colors.greenAccent : null),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go('/events/${ev.eventId}'),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
