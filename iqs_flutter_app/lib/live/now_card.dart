import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../data/api.dart';
import '../widgets/common.dart';
import '../widgets/run_chart.dart';
import 'live_controller.dart';

/// The run on track, with its numbers as they arrive.
class NowCard extends ConsumerWidget {
  const NowCard({super.key, required this.kind, required this.page, required this.section});

  final String kind;
  final Json page, section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final controller = ref.read(liveProvider.notifier);
    final held = section['track'] == 'held';
    final loaded = page['current'][kind] as Json?;
    // Just after a change, the page can still have the run before this one.
    final run = loaded?['run_id'] == section['run_id'] ? loaded : null;
    final about = [
      if (kind == 'pull') page['hook']?['hook_name'],
      run?['tractor_name'],
    ].nonNulls.join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RowsCard(children: [
        InkWell(
          onTap: () => context.openTeam(section['team_id']),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 4, 10),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Icon(held ? Icons.pause : Icons.circle, size: held ? 14 : 10, color: held ? c.muted : c.live),
                    const SizedBox(width: 6),
                    Text('${kindNames[kind]!.toUpperCase()} ${held ? 'ON HOLD' : 'NOW'}',
                        style: context.text.labelSmall?.copyWith(color: held ? c.muted : c.live)),
                  ]),
                  const SizedBox(height: 2),
                  Text(section['team_name'] as String? ?? '', style: context.text.headlineMedium),
                  if (about.isNotEmpty) Text(about, style: context.text.bodySmall),
                ]),
              ),
              if (section['team_id'] case final int team) FavoriteButton(team),
            ]),
          ),
        ),
        if (kind == 'pull') _Pull(controller.trace, page),
        if (kind == 'durability') _Durability(controller),
      ]),
    );
  }
}

class _Number extends StatelessWidget {
  const _Number(this.value, this.unit, {this.label, this.big = false});
  final String value, unit;
  final String? label;
  final bool big;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (label != null) Text(label!, style: context.text.bodySmall),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
            Text(
              value,
              style: TextStyle(
                fontFamily: 'Work Sans',
                fontWeight: FontWeight.w700,
                fontSize: big ? 64 : 28,
                height: big ? 1.05 : 1.2,
                color: context.colors.heading,
                fontFeatures: steadyDigits,
              ),
            ),
            const SizedBox(width: 4),
            Text(unit, style: big ? context.text.headlineSmall : context.text.bodySmall),
          ]),
        ),
      ]);
}

class _Pull extends StatelessWidget {
  const _Pull(this.trace, this.page);
  final PullTrace trace;
  final Json page;

  /// Where this distance would put the team among the leaders.
  String? _place(double distance) {
    final ahead = [
      for (final leader in (page['leaders']['pull'] as List).cast<Json>())
        if ((leader['distance'] as num) > distance) (leader['distance'] as num).toDouble(),
    ];
    if (ahead.isEmpty) return 'In the lead';
    final gap = (ahead.last - distance).toStringAsFixed(1);
    // Only the top five are known.
    return ahead.length >= 5 ? '$gap ft to reach the top 5' : '${ordinal(ahead.length + 1)} so far, $gap ft from ${ordinal(ahead.length)}';
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: ListenableBuilder(
          listenable: trace,
          builder: (context, _) {
            final now = trace.latest;
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _Number(now?.distance.toStringAsFixed(1) ?? '0.0', 'ft', big: true),
              Text(now == null ? 'Waiting for the first reading' : _place(now.distance) ?? '',
                  style: context.text.titleMedium?.copyWith(color: context.colors.accent, fontFeatures: steadyDigits)),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: _Number(now?.speed.toStringAsFixed(1) ?? '–', 'mph', label: 'Speed')),
                Expanded(child: _Number(now == null ? '–' : points(now.force.round()), 'lb', label: 'Force')),
              ]),
              const SizedBox(height: 16),
              RunChart(
                x: [for (final p in trace.points) p.distance],
                xUnit: 'ft',
                minX: 100,
                panelHeight: 72,
                lines: [
                  ChartLine('Force', 'lb', [for (final p in trace.points) p.force]),
                  ChartLine('Speed', 'mph', [for (final p in trace.points) p.speed], digits: 1),
                ],
              ),
            ]);
          },
        ),
      );
}

class _Durability extends StatefulWidget {
  const _Durability(this.live);
  final LiveController live;

  @override
  State<_Durability> createState() => _DurabilityState();
}

class _DurabilityState extends State<_Durability> {
  late final _tick = Timer.periodic(const Duration(milliseconds: 500), (_) => setState(() {}));

  @override
  void initState() {
    super.initState();
    _tick;
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: ListenableBuilder(
          listenable: Listenable.merge([widget.live.durabilityClock, widget.live.wheelSpeed]),
          builder: (context, _) {
            final time = widget.live.durabilityClock.value;
            final speed = widget.live.wheelSpeed.value;
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _Number('${time?.laps ?? 0}', time?.laps == 1 ? 'lap' : 'laps', big: true),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: _Number(time == null ? '–' : clock(max(0, time.remaining)), '', label: 'Time left')),
                Expanded(child: _Number(speed?.toStringAsFixed(1) ?? '–', 'mph', label: 'Speed')),
              ]),
            ]);
          },
        ),
      );
}
