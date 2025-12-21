import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class EventHomePage extends StatelessWidget {
  const EventHomePage({super.key, required this.eventId});
  final int eventId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Event $eventId')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _NavCard(
            icon: Icons.live_tv,
            title: 'Live Pull',
            subtitle: 'Current team, distance, leaders',
            onTap: () => context.go('/events/$eventId/live'),
          ),
          _NavCard(
            icon: Icons.schedule,
            title: 'Today\'s Schedule',
            subtitle: 'Presentations, defense, awards…',
            onTap: () => context.go('/events/$eventId/schedule'),
          ),
          _NavCard(
            icon: Icons.groups,
            title: 'Teams',
            subtitle: 'Roster for this event',
            onTap: () => context.go('/events/$eventId/teams'),
          ),
          // Later:
          // Results, Awards, Tech-In, etc.
        ],
      ),
    );
  }
}

class _NavCard extends StatelessWidget {
  const _NavCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(icon, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
