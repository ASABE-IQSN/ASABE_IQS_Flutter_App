import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme.dart';
import '../data/api.dart';
import '../data/store.dart';
import '../widgets/api_page.dart';
import '../widgets/common.dart';

class TeamsPage extends ConsumerStatefulWidget {
  const TeamsPage({super.key, required this.scroll});
  final ScrollController scroll;

  @override
  ConsumerState<TeamsPage> createState() => _TeamsPageState();
}

class _TeamsPageState extends ConsumerState<TeamsPage> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final favorites = ref.watch(favoritesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Teams')),
      body: Column(children: [
        SearchBox(hint: 'Search teams', onChanged: (s) => setState(() => _search = s)),
        Expanded(
          child: ApiPage('teams/', controller: widget.scroll, slivers: (page) {
            final classes = [
              for (final group in page.list)
                (
                  group['name'] as String? ?? 'Other teams',
                  [
                    for (final team in (group['teams'] as List).cast<Json>())
                      if (matches(_search,
                          [team['team_name'], team['team_abbreviation'], team['team_number'], team['nickname']]))
                        team,
                  ]
                ),
            ];
            final starred = [
              for (final (_, teams) in classes)
                for (final team in teams) if (favorites.contains(team['team_id'])) team,
            ];
            return [
              if (classes.every((c) => c.$2.isEmpty))
                const SliverToBoxAdapter(child: Message(icon: Icons.search_off, title: 'No teams found')),
              if (starred.isNotEmpty)
                ..._group('Favorites', starred)
              else if (_search.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Text('Tap a star to keep a team at the top and pick it out in results.',
                        style: context.text.bodyMedium),
                  ),
                ),
              for (final (name, teams) in classes) if (teams.isNotEmpty) ..._group(name, teams),
            ];
          }),
        ),
      ]),
    );
  }

  List<Widget> _group(String title, List<Json> teams) => [
        SliverToBoxAdapter(child: SectionTitle(title)),
        SliverList.builder(
          itemCount: teams.length,
          itemBuilder: (context, i) {
            final team = teams[i];
            return ListTile(
              contentPadding: const EdgeInsets.only(left: 16, right: 4),
              title: Text(team['team_name'] as String),
              subtitle: team['nickname'] == null ? null : Text(team['nickname'] as String),
              trailing: FavoriteButton(team['team_id'] as int),
              onTap: () => context.openTeam(team['team_id']),
            );
          },
        ),
      ];
}
