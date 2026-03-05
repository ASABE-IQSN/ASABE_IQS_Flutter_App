import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../shared/api/providers.dart';

class PullDetailPage extends ConsumerWidget {
  const PullDetailPage({super.key, required this.pullId});
  final int pullId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(pullDetailProvider(pullId));

    return detailAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Pull Detail')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: const Text('Pull Detail')),
        body: Center(child: Text('Error: $e')),
      ),
      data: (pull) {
        final teamName = pull['team_name'] ?? '';
        final teamAbbr = pull['team_abbreviation'] ?? '';
        final hookName = pull['hook_name'] ?? '';
        final distance = pull['final_distance'];
        final chartData = (pull['chart_data'] as Map<String, dynamic>?) ?? {};
        final distances = _toDoubleList(chartData['distances']);
        final speeds = _toDoubleList(chartData['speeds']);
        final forces = _toDoubleList(chartData['forces']);
        final hasChart = distances.isNotEmpty;

        return Scaffold(
          appBar: AppBar(title: Text('$teamAbbr $hookName')),
          body: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(teamName as String,
                          style: Theme.of(context).textTheme.headlineSmall),
                      const SizedBox(height: 4),
                      Text('Hook: $hookName'),
                      if (distance != null)
                        Text('Final Distance: ${(distance as num).toStringAsFixed(2)} ft',
                            style: Theme.of(context).textTheme.titleLarge),
                    ],
                  ),
                ),
              ),
              if (hasChart) ...[
                const SizedBox(height: 12),
                _ChartCard(
                  title: 'Distance vs Sample',
                  data: distances,
                  color: Colors.blue,
                  yLabel: 'ft',
                ),
                _ChartCard(
                  title: 'Speed vs Sample',
                  data: speeds,
                  color: Colors.green,
                  yLabel: 'mph',
                ),
                _ChartCard(
                  title: 'Force vs Sample',
                  data: forces,
                  color: Colors.red,
                  yLabel: 'lbs',
                ),
              ] else
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No sensor data available for this pull'),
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

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.title,
    required this.data,
    required this.color,
    this.yLabel,
  });

  final String title;
  final List<double> data;
  final Color color;
  final String? yLabel;

  @override
  Widget build(BuildContext context) {
    // Downsample for performance if needed
    final displayData = data.length > 500
        ? [for (int i = 0; i < data.length; i += (data.length ~/ 500)) data[i]]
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
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: true),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 42,
                        getTitlesWidget: (v, _) => Text(
                          v.toStringAsFixed(1),
                          style: const TextStyle(fontSize: 10),
                        ),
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
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
