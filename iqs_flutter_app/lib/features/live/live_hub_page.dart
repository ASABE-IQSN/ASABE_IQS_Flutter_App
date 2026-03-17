import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';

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
            gradientColors: const [Color(0xFF1A2760), Color(0xFF0A2A4A)],
            accentColor: IqsTheme.primary,
            onTap: () => context.push('/live/pull'),
          ),
          _LiveNavCard(
            icon: Icons.timer_outlined,
            title: 'Durability',
            subtitle: 'Live durability run tracking',
            gradientColors: const [Color(0xFF0A2A1A), Color(0xFF081A08)],
            accentColor: const Color(0xFF4ADE80),
            onTap: () => context.push('/live/durability'),
          ),
          _LiveNavCard(
            icon: Icons.agriculture,
            title: 'Maneuverability',
            subtitle: 'Coming soon',
            gradientColors: const [Color(0xFF1A1800), Color(0xFF100F00)],
            accentColor: const Color(0xFFFBBF24),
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
    required this.gradientColors,
    required this.accentColor,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final List<Color> gradientColors;
  final Color accentColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: enabled
                    ? gradientColors
                    : [IqsTheme.surfaceCard, IqsTheme.surfaceCard],
              ),
              border: Border.all(
                color:
                    enabled ? accentColor.withAlpha(80) : IqsTheme.border,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: accentColor.withAlpha(enabled ? 30 : 15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      icon,
                      color: enabled ? accentColor : IqsTheme.muted,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                color: enabled
                                    ? IqsTheme.onSurface
                                    : IqsTheme.muted,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: IqsTheme.muted),
                        ),
                      ],
                    ),
                  ),
                  if (enabled)
                    Icon(Icons.chevron_right,
                        color: accentColor.withAlpha(180))
                  else
                    Icon(Icons.lock_outline,
                        color: IqsTheme.muted.withAlpha(100), size: 18),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
