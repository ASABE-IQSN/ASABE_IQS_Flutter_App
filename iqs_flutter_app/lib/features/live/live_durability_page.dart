import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/api/api_client.dart';
import '../../core/dio_provider.dart';

class LiveDurabilityPage extends ConsumerStatefulWidget {
  const LiveDurabilityPage({super.key});

  @override
  ConsumerState<LiveDurabilityPage> createState() => _State();
}

class _State extends ConsumerState<LiveDurabilityPage> {
  Timer? _timer;
  Map<String, dynamic>? status;
  Map<String, dynamic>? info;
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
        api.durabilityStatus(),
        api.durabilityInfo(),
      ]);
      if (!mounted) return;
      setState(() {
        status = results[0];
        info = results[1];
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
    final tractorName = info?['tractor_name']?.toString() ?? '--';
    final currentLap = status?['current_lap']?.toString() ?? '--';
    final totalLaps = status?['total_laps']?.toString() ?? '--';
    final elapsed = status?['elapsed_time']?.toString() ?? '--';
    final statusVal = status?['status']?.toString() ?? '--';
    final nextTeams = (info?['next_teams'] is List)
        ? (info!['next_teams'] as List)
        : const [];

    return Scaffold(
      appBar: AppBar(title: const Text('Live Durability')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          if (lastError != null)
            Card(
              color: Colors.red.withAlpha(40),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text('Connection error',
                    style: const TextStyle(fontSize: 12)),
              ),
            ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Current Run',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text('$teamName (#$teamNumber)',
                      style: Theme.of(context).textTheme.titleLarge),
                  Text('Tractor: $tractorName'),
                  const SizedBox(height: 8),
                  Text('Status: $statusVal'),
                  Text('Lap: $currentLap / $totalLaps'),
                  Text('Elapsed: $elapsed'),
                ],
              ),
            ),
          ),
          if (nextTeams.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Up Next',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    ...nextTeams.map((t) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text(t.toString()),
                        )),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
