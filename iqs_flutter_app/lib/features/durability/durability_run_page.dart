import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../shared/api/providers.dart';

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

        return Scaffold(
          appBar: AppBar(title: Text('$teamName Durability')),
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
                      Text('State: $state'),
                      if (totalLaps != null) Text('Total Laps: $totalLaps'),
                    ],
                  ),
                ),
              ),
              if (hasChart) ...[
                const SizedBox(height: 12),
                _SimpleChart(title: 'Speed', data: speeds, color: Colors.blue),
                _SimpleChart(title: 'Pressure', data: pressures, color: Colors.orange),
                _SimpleChart(title: 'Power', data: powers, color: Colors.green),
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

class _SimpleChart extends StatelessWidget {
  const _SimpleChart({required this.title, required this.data, required this.color});
  final String title;
  final List<double> data;
  final Color color;

  @override
  Widget build(BuildContext context) {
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
              child: LineChart(LineChartData(
                gridData: const FlGridData(show: true),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 42,
                      getTitlesWidget: (v, _) =>
                          Text(v.toStringAsFixed(1), style: const TextStyle(fontSize: 10)),
                    ),
                  ),
                  bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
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
              )),
            ),
          ],
        ),
      ),
    );
  }
}
