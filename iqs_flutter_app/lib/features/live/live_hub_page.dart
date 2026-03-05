import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class LiveHubPage extends StatelessWidget {
  const LiveHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Live Events')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _LiveNavCard(
            icon: Icons.speed,
            title: 'Pull',
            subtitle: 'Live pull distance, speed, and force',
            onTap: () => context.push('/live/pull'),
          ),
          _LiveNavCard(
            icon: Icons.timer,
            title: 'Durability',
            subtitle: 'Live durability run tracking',
            onTap: () => context.push('/live/durability'),
          ),
          _LiveNavCard(
            icon: Icons.directions_car,
            title: 'Maneuverability',
            subtitle: 'Coming soon',
            onTap: null,
          ),
        ],
      ),
    );
  }
}

class _LiveNavCard extends StatelessWidget {
  const _LiveNavCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, size: 32),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: onTap != null ? const Icon(Icons.chevron_right) : null,
        onTap: onTap,
      ),
    );
  }
}
