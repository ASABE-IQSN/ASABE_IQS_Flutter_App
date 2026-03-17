import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../shared/api/providers.dart';
import '../../shared/widgets/photo_gallery.dart';
import '../../core/theme.dart';

class DurabilityRunPage extends ConsumerWidget {
  const DurabilityRunPage({super.key, required this.runId});
  final int runId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(durabilityRunDetailProvider(runId));

    return detailAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Durability Run')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: const Text('Durability Run')),
        body: Center(child: Text('Error: $e')),
      ),
      data: (run) {
        final teamName = run['team_name'] ?? '';
        final totalLaps = run['total_laps'];
        final state = run['state'] ?? '';
        final chartData = (run['chart_data'] as Map<String, dynamic>?) ?? {};
        final speeds = _toDoubleList(chartData['speeds']);
        final pressures = _toDoubleList(chartData['pressures']);
        final powers = _toDoubleList(chartData['powers']);
        final hasChart = speeds.isNotEmpty;
        final rawPhotos = (run['photos'] as List?) ?? [];
        final photos =
            rawPhotos.map((p) => p as Map<String, dynamic>).toList();

        return Scaffold(
          appBar: AppBar(title: Text('$teamName Durability')),
          body: ListView(
            padding: const EdgeInsets.only(bottom: 16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(teamName as String,
                          style:
                              Theme.of(context).textTheme.headlineSmall),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          if (totalLaps != null) ...[
                            Text(
                              '$totalLaps',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(color: const Color(0xFF4ADE80)),
                            ),
                            const SizedBox(width: 4),
                            const Text('laps',
                                style: TextStyle(color: IqsTheme.muted)),
                            const SizedBox(width: 16),
                          ],
                          _StateChip(state: state),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              if (photos.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
                  child: Text(
                    'PHOTOS',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: IqsTheme.muted,
                          letterSpacing: 1.2,
                        ),
                  ),
                ),
                PhotoGallery(photos: photos),
              ],

              if (hasChart) ...[
                const SizedBox(height: 8),
                _SimpleChart(
                    title: 'Speed',
                    data: speeds,
                    color: IqsTheme.primary),
                _SimpleChart(
                    title: 'Pressure',
                    data: pressures,
                    color: const Color(0xFFFBBF24)),
                _SimpleChart(
                    title: 'Power',
                    data: powers,
                    color: const Color(0xFF4ADE80)),
              ] else
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No sensor data available'),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  List<double> _toDoubleList(dynamic raw) {
    if (raw is! List) return [];
    return raw.map((e) => (e as num).toDouble()).toList();
  }
}

class _StateChip extends StatelessWidget {
  const _StateChip({required this.state});
  final String state;

  @override
  Widget build(BuildContext context) {
    final Color color;
    switch (state.toLowerCase()) {
      case 'completed':
        color = const Color(0xFF4ADE80);
      case 'running':
        color = IqsTheme.primary;
      case 'dnf':
        color = const Color(0xFFF87171);
      default:
        color = IqsTheme.muted;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withAlpha(80)),
      ),
      child: Text(state,
          style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w500)),
    );
  }
}

class _SimpleChart extends StatelessWidget {
  const _SimpleChart(
      {required this.title, required this.data, required this.color});
  final String title;
  final List<double> data;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final displayData = data.length > 500
        ? [
            for (int i = 0; i < data.length; i += (data.length ~/ 500))
              data[i]
          ]
        : data;

    final spots = displayData
        .asMap()
        .entries
        .map((e) => FlSpot(e.key.toDouble(), e.value))
        .toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 12),
            SizedBox(
              height: 200,
              child: LineChart(LineChartData(
                gridData: FlGridData(
                  show: true,
                  getDrawingHorizontalLine: (_) =>
                      const FlLine(color: IqsTheme.border, strokeWidth: 1),
                  getDrawingVerticalLine: (_) =>
                      const FlLine(color: IqsTheme.border, strokeWidth: 1),
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 42,
                      getTitlesWidget: (v, _) => Text(
                          v.toStringAsFixed(1),
                          style: const TextStyle(
                              fontSize: 10, color: IqsTheme.muted)),
                    ),
                  ),
                  bottomTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: color,
                    barWidth: 2,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: color.withAlpha(25),
                    ),
                  ),
                ],
              )),
            ),
          ],
        ),
      ),
    );
  }
}
