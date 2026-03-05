import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../shared/api/providers.dart';
import '../../shared/models/models.dart';

class EventDetailPage extends ConsumerWidget {
  const EventDetailPage({super.key, required this.eventId});
  final int eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(eventDetailProvider(eventId));

    return detailAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Event')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: const Text('Event')),
        body: Center(child: Text('Error: $e')),
      ),
      data: (detail) {
        final name = (detail['event_name'] as String?) ?? 'Event';
        return DefaultTabController(
          length: 4,
          child: Scaffold(
            appBar: AppBar(
              title: Text(name),
              bottom: const TabBar(
                isScrollable: true,
                tabs: [
                  Tab(text: 'Overview'),
                  Tab(text: 'Teams'),
                  Tab(text: 'Schedule'),
                  Tab(text: 'Results'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _OverviewTab(eventId: eventId, detail: detail),
                _TeamsTab(eventId: eventId),
                _ScheduleTab(eventId: eventId),
                _ResultsTab(eventId: eventId),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({required this.eventId, required this.detail});
  final int eventId;
  final Map<String, dynamic> detail;

  @override
  Widget build(BuildContext context) {
    final hooks = (detail['hooks'] as List?) ?? [];
    final dt = detail['event_datetime'];
    final dateStr = dt is String
        ? DateFormat.yMMMd().format(DateTime.parse(dt))
        : 'TBD';

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(detail['event_name'] as String? ?? '',
                    style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text('Date: $dateStr'),
                if (detail['event_active'] == true)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Chip(label: Text('Active'), backgroundColor: Colors.green),
                  ),
              ],
            ),
          ),
        ),
        if (hooks.isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Hooks', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  ...hooks.map((h) => Text('- ${h['hook_name']}')),
                ],
              ),
            ),
          ),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: const Icon(Icons.bar_chart),
            title: const Text('Detailed Results'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/events/$eventId/results'),
          ),
        ),
      ],
    );
  }
}

class _TeamsTab extends ConsumerWidget {
  const _TeamsTab({required this.eventId});
  final int eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teamsAsync = ref.watch(eventTeamsProvider(eventId));
    return teamsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
      data: (teams) {
        final sorted = List<EventTeamEntry>.from(teams)
          ..sort((a, b) => (b.totalScore ?? 0).compareTo(a.totalScore ?? 0));

        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(eventTeamsProvider(eventId)),
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: sorted.length,
            itemBuilder: (context, i) {
              final et = sorted[i];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text('${i + 1}')),
                  title: Text(et.teamName ?? 'Team ${et.teamId}'),
                  subtitle: Text('#${et.teamNumber ?? ''} ${et.teamAbbreviation ?? ''}'),
                  trailing: Text('${et.totalScore ?? '-'} pts',
                      style: Theme.of(context).textTheme.titleSmall),
                  onTap: () => context.push('/team-events/$eventId/${et.teamId}'),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _ScheduleTab extends ConsumerWidget {
  const _ScheduleTab({required this.eventId});
  final int eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(eventScheduleProvider(eventId));
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
      data: (items) {
        if (items.isEmpty) return const Center(child: Text('No schedule items'));
        final list = List<ScheduleItem>.from(items);
        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: list.length,
          itemBuilder: (context, i) {
            final item = list[i];
            final timeStr = item.datetime != null
                ? DateFormat.jm().format(item.datetime!)
                : '';
            return Card(
              child: ListTile(
                leading: Text(timeStr, style: Theme.of(context).textTheme.bodySmall),
                title: Text(item.name),
                subtitle: item.teamName != null ? Text(item.teamName!) : null,
              ),
            );
          },
        );
      },
    );
  }
}

class _ResultsTab extends ConsumerWidget {
  const _ResultsTab({required this.eventId});
  final int eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pullsAsync = ref.watch(eventPullsProvider(eventId));
    return pullsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
      data: (hookGroups) {
        if (hookGroups.isEmpty) return const Center(child: Text('No results yet'));
        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: hookGroups.length,
          itemBuilder: (context, i) {
            final group = hookGroups[i];
            final hookName = (group['hook_name'] as String?) ?? 'Hook';
            final pulls = (group['pulls'] as List?) ?? [];
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(hookName, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    ...pulls.map((p) {
                      final ps = PullSummary.fromJson(p as Map<String, dynamic>);
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(ps.teamName ?? 'Unknown'),
                        trailing: Text('${ps.finalDistance?.toStringAsFixed(2) ?? '-'} ft'),
                        onTap: () => context.push('/pulls/${ps.pullId}'),
                      );
                    }),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
