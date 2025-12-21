import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class EventDetailPage extends StatelessWidget {
  const EventDetailPage({super.key, required this.eventId});
  final int eventId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Event $eventId')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Event detail scaffold (wire your endpoint next)',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => context.go('/events/$eventId/live'),
              icon: const Icon(Icons.live_tv),
              label: const Text('Live'),
            ),
          ],
        ),
      ),
    );
  }
}
