import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../shared/api/providers.dart';
import '../../shared/models/models.dart';
import '../../core/theme.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = ref.watch(eventsListProvider);

    return Scaffold(
      body: eventsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error loading events:\n$e')),
        data: (events) {
          final sorted = List<EventSummary>.from(events)
            ..sort((a, b) {
              if (a.eventActive && !b.eventActive) return -1;
              if (!a.eventActive && b.eventActive) return 1;
              final da = a.eventDatetime ?? DateTime(1900);
              final db = b.eventDatetime ?? DateTime(1900);
              return db.compareTo(da);
            });

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(eventsListProvider),
            child: CustomScrollView(
              slivers: [
                _HeroBanner(),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(12, 16, 12, 4),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      'Events',
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(color: IqsTheme.muted, letterSpacing: 1),
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => _EventCard(ev: sorted[i]),
                    childCount: sorted.length,
                  ),
                ),
                const SliverPadding(padding: EdgeInsets.only(bottom: 16)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Container(
        height: 200,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1A2760), Color(0xFF0A2A4A)],
          ),
        ),
        child: Stack(
          children: [
            // Subtle diagonal grid pattern
            Positioned.fill(
              child: CustomPaint(painter: _GridPainter()),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.asset(
                    'assets/images/iqs_logo.png',
                    height: 56,
                    fit: BoxFit.contain,
                    alignment: Alignment.centerLeft,
                  ),
                  const Spacer(),
                  Text(
                    'International Quarter Scale',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: IqsTheme.muted,
                          letterSpacing: 1.2,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x0DFFFFFF)
      ..strokeWidth = 1;
    const step = 32.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _EventCard extends StatelessWidget {
  const _EventCard({required this.ev});
  final EventSummary ev;

  @override
  Widget build(BuildContext context) {
    final dateStr = ev.eventDatetime != null
        ? DateFormat.yMMMd().format(ev.eventDatetime!)
        : 'Date TBD';

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push('/events/${ev.eventId}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Left accent bar
              Container(
                width: 3,
                height: 44,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  color: ev.eventActive
                      ? const Color(0xFF4ADE80)
                      : IqsTheme.border,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            ev.eventName,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        if (ev.eventActive) const _PulsingDot(),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      dateStr,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: IqsTheme.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, color: IqsTheme.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _PulsingDot extends StatefulWidget {
  const _PulsingDot();

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.35, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _anim,
      child: const Icon(Icons.circle, color: Color(0xFF4ADE80), size: 10),
    );
  }
}
