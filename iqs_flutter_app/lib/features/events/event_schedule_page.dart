import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'events_providers.dart';

class EventSchedulePage extends ConsumerWidget {
  const EventSchedulePage({super.key, required this.eventId});
  final int eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncSchedule = ref.watch(todayScheduleProvider);

    return Scaffold(
      appBar: AppBar(title: Text('Schedule • Event $eventId')),
      body: asyncSchedule.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Padding(
          padding: const EdgeInsets.all(16),
          child: Text('Failed to load schedule:\n$e'),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const Center(child: Text('No schedule items.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final it = items[i];

              final timeLabel = it.time ??
                  (it.startsAt != null
                      ? '${it.startsAt!.hour.toString().padLeft(2, '0')}:${it.startsAt!.minute.toString().padLeft(2, '0')}'
                      : '—');

              return Card(
                child: ListTile(
                  leading: Text(
                    timeLabel,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  title: Text(it.name),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
