import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/api/api_client.dart';
import '../../core/dio_provider.dart';

class LivePullPage extends ConsumerStatefulWidget {
  const LivePullPage({super.key});

  @override
  ConsumerState<LivePullPage> createState() => _LivePullPageState();
}

class _LivePullPageState extends ConsumerState<LivePullPage> {
  Timer? _timer;
  Map<String, dynamic>? status;
  Map<String, dynamic>? info;
  Map<String, dynamic>? data;
  Object? lastError;

  @override
  void initState() {
    super.initState();
    _tick();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _tick() async {
    try {
      final api = LiveApiClient(ref.read(liveDioProvider));
      final results = await Future.wait([
        api.pullStatus(),
        api.pullInfo(),
        api.pullData(),
      ]);
      if (!mounted) return;
      setState(() {
        status = results[0];
        info = results[1];
        data = results[2];
        lastError = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => lastError = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final teamName = info?['team_name']?.toString() ?? '--';
    final teamNumber = info?['team_number']?.toString() ?? '--';
    final hookName = info?['hook_name']?.toString() ?? '--';
    final pullId = status?['pull_id']?.toString() ?? '--';
    final statusVal = status?['status']?.toString() ?? '--';
    final speed = data?['speed']?.toString() ?? '--';
    final force = data?['force']?.toString() ?? '--';
    final distance = data?['distance']?.toString() ?? '--';
    final leaders = (info?['hook_leaders'] is List)
        ? (info!['hook_leaders'] as List)
        : const [];

    return Scaffold(
      appBar: AppBar(title: const Text('Live Pull')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          if (lastError != null)
            Card(
              color: Colors.red.withAlpha(40),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text('Connection error: $lastError',
                    style: const TextStyle(fontSize: 12)),
              ),
            ),

          // Current pull info
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Current Pull',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text('$teamName (#$teamNumber)',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text('Hook: $hookName'),
                  Text('Pull $pullId  -  $statusVal'),
                ],
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Metrics
          Row(
            children: [
              Expanded(child: _MetricCard(label: 'Distance', value: distance, unit: 'ft')),
              const SizedBox(width: 8),
              Expanded(child: _MetricCard(label: 'Speed', value: speed, unit: 'mph')),
              const SizedBox(width: 8),
              Expanded(child: _MetricCard(label: 'Force', value: force, unit: 'lbs')),
            ],
          ),

          const SizedBox(height: 8),

          // Leaderboard
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Hook Leaders',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  if (leaders.isEmpty)
                    const Text('No leaders yet.')
                  else
                    ...leaders.take(10).toList().asMap().entries.map((entry) {
                      final idx = entry.key;
                      final m = entry.value as Map;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          children: [
                            SizedBox(width: 24, child: Text('${idx + 1}.')),
                            Expanded(child: Text(
                                m['team']?.toString() ?? '--',
                                overflow: TextOverflow.ellipsis)),
                            Text('${m['distance'] ?? '--'} ft'),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.value, this.unit});
  final String label;
  final String value;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(label, style: Theme.of(context).textTheme.labelSmall),
            const SizedBox(height: 4),
            Text(value, style: Theme.of(context).textTheme.headlineSmall),
            if (unit != null)
              Text(unit!, style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      ),
    );
  }
}
