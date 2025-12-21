import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../events/events_providers.dart';

class LivePage extends ConsumerStatefulWidget {
  const LivePage({super.key, required this.eventId});
  final int eventId;

  @override
  ConsumerState<LivePage> createState() => _LivePageState();
}

class _LivePageState extends ConsumerState<LivePage> {
  Timer? _timer;

  Map<String, dynamic>? status;
  Map<String, dynamic>? info;
  Map<String, dynamic>? data;
  Object? lastError;

  @override
  void initState() {
    super.initState();
    _tick(); // immediate fetch
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _tick() async {
    try {
      final api = ref.read(eventsApiProvider);
      final s = await api.liveStatus();
      final i = await api.liveInfo();
      final d = await api.liveData();

      if (!mounted) return;
      setState(() {
        status = s;
        info = i;
        data = d;
        lastError = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        lastError = e;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final teamName = info?['team_name']?.toString() ?? '—';
    final teamNumber = info?['team_number']?.toString() ?? '—';
    final hookName = info?['hook_name']?.toString() ?? '—';

    final pullId = status?['pull_id']?.toString() ?? '—';
    final statusVal = status?['status']?.toString() ?? '—';

    final speed = data?['speed']?.toString() ?? '—';
    final force = data?['force']?.toString() ?? '—';
    final distance = data?['distance']?.toString() ?? '—';

    final leaders = (info?['hook_leaders'] is List) ? (info!['hook_leaders'] as List) : const [];

    return Scaffold(
      appBar: AppBar(title: Text('Live • Event ${widget.eventId}')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          if (lastError != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text('Live update error:\n$lastError'),
              ),
            ),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Current Pull', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text('$teamName  (#$teamNumber)'),
                  const SizedBox(height: 6),
                  Text('Hook: $hookName'),
                  const SizedBox(height: 6),
                  Text('Pull ID: $pullId   •   Status: $statusVal'),
                ],
              ),
            ),
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(child: _MetricCard(label: 'Distance', value: distance)),
              const SizedBox(width: 10),
              Expanded(child: _MetricCard(label: 'Speed', value: speed)),
              const SizedBox(width: 10),
              Expanded(child: _MetricCard(label: 'Force', value: force)),
            ],
          ),

          const SizedBox(height: 10),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Hook Leaders', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  if (leaders.isEmpty)
                    const Text('No leaders yet.')
                  else
                    ...leaders.take(8).map((x) {
                      final m = x as Map;
                      final t = m['team']?.toString() ?? '—';
                      final d = m['distance']?.toString() ?? '—';
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Expanded(child: Text(t, overflow: TextOverflow.ellipsis)),
                            Text('$d ft'),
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
  const _MetricCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(label, style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: 6),
            Text(value, style: Theme.of(context).textTheme.titleLarge),
          ],
        ),
      ),
    );
  }
}
