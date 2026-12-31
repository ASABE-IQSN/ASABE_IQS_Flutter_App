import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/format.dart';
import '../data/api.dart';
import '../data/store.dart';
import '../widgets/api_page.dart';
import '../widgets/common.dart';
import 'live_page.dart';

class SchedulePage extends ConsumerStatefulWidget {
  const SchedulePage(this.eventId, {super.key});
  final int eventId;

  @override
  ConsumerState<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends ConsumerState<SchedulePage> {
  bool _favoritesOnly = false;

  @override
  Widget build(BuildContext context) {
    final favorites = ref.watch(favoritesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Schedule')),
      body: ApiPage(
        'events/${widget.eventId}/schedule/',
        header: [
          if (favorites.isNotEmpty)
            SliverToBoxAdapter(
              child: Choices(
                options: const {false: 'Everyone', true: 'Favorites'},
                selected: _favoritesOnly,
                onSelected: (only) => setState(() => _favoritesOnly = only),
              ),
            ),
        ],
        slivers: (page) {
          final days = <String, List<Json>>{};
          for (final item in page.list) {
            if (_favoritesOnly && !favorites.contains(item['team_id'])) continue;
            (days[day(eventTime(item['datetime']))] ??= []).add(item);
          }
          return [
            if (days.isEmpty)
              const SliverToBoxAdapter(child: Message(icon: Icons.event_outlined, title: 'Nothing scheduled')),
            for (final MapEntry(key: day, value: items) in days.entries) ...[
              SliverToBoxAdapter(child: SectionTitle(day)),
              SliverList.builder(itemCount: items.length, itemBuilder: (_, i) => ScheduleRow(items[i])),
            ],
          ];
        },
      ),
    );
  }
}
