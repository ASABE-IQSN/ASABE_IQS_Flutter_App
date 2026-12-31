import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../data/api.dart';
import '../data/photo.dart';
import '../tractors/tractor_page.dart';
import '../tractors/tractors_page.dart';
import '../widgets/api_page.dart';
import '../widgets/common.dart';

class TeamPage extends StatelessWidget {
  const TeamPage(this.teamId, {super.key});
  final int teamId;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Team'), actions: [FavoriteButton(teamId)]),
        body: ApiPage('teams/$teamId/', slivers: (page) => _content(context, page.map)),
      );

  List<Widget> _content(BuildContext context, Json team) {
    final hero = Photo.of(team['hero_photo'] as Json?);
    final photos = [
      ?hero,
      for (final photo in Photo.all(team['photos'])) if (photo.full != hero?.full) photo,
    ];
    final info = team['info'] as Json? ?? const {};
    final links = teamLinks(info);
    final history = (team['event_history'] as List? ?? []).cast<Json>();
    return [
      SliverList.list(children: [
        if (photos.isNotEmpty) HeroPhoto(photos),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(team['team_name'] as String, style: context.text.headlineMedium),
            Text([info['nickname'], (team['team_class'] as Json?)?['name']].nonNulls.join(' · '),
                style: context.text.bodyMedium),
            if (info['bio'] case final String bio) ...[
              const SizedBox(height: 8),
              Text(bio, style: context.text.bodyLarge),
            ],
            if (links.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Wrap(spacing: 8, children: [
                  for (final MapEntry(:key, :value) in links.entries)
                    ActionChip(
                      label: Text(key),
                      onPressed: () => launchUrl(value, mode: LaunchMode.externalApplication),
                    ),
                ]),
              ),
          ]),
        ),
        _Tractors(team['team_name'] as String),
        if (history.isNotEmpty) ...[
          const SectionTitle('Events'),
          RowsCard(children: [
            for (final event in history)
              ListTile(
                title: Text(event['event_name'] as String),
                subtitle: Text(date(eventTime(event['event_datetime']))),
                trailing: event['total_score'] == null
                    ? const Icon(Icons.chevron_right)
                    : Text('${points(event['total_score'] as num)} pts', style: context.text.titleMedium),
                onTap: () => context.push('/teams/$teamId/events/${event['event_id']}'),
              ),
          ]),
        ],
        if (photos.length > 1) const SectionTitle('Photos'),
      ]),
      if (photos.length > 1) PhotoGrid(photos),
    ];
  }
}

/// The tractors this team built, newest first.
class _Tractors extends ConsumerWidget {
  const _Tractors(this.team);
  final String team;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tractors = [
      for (final tractor in ref.watch(pageProvider('tractors/')).value?.list ?? const <Json>[])
        if (tractor['original_team_name'] == team)
          if (Photo.of(tractor) case final photo?) (tractor, photo),
    ]..sort((a, b) => (b.$1['year'] as int? ?? 0).compareTo(a.$1['year'] as int? ?? 0));
    if (tractors.isEmpty) return const SizedBox.shrink();
    return Column(children: [
      const SectionTitle('Tractors'),
      SizedBox(
        height: 180,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: tractors.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (_, i) => SizedBox(width: 220, child: TractorTile(tractors[i].$1, tractors[i].$2)),
        ),
      ),
    ]);
  }
}

/// A team's own pages. Some are saved as a name, others as an address.
Map<String, Uri> teamLinks(Json info) {
  const sites = {
    'instagram': ('Instagram', 'instagram.com/'),
    'facebook': ('Facebook', 'facebook.com/'),
    'youtube': ('YouTube', 'youtube.com/'),
    'linkedin': ('LinkedIn', 'linkedin.com/company/'),
    'website': ('Website', ''),
  };
  final links = <String, Uri>{};
  for (final MapEntry(key: type, value: (label, start)) in sites.entries) {
    final saved = (info[type] as String? ?? '').trim();
    if (saved.isEmpty) continue;
    final bare = saved.replaceFirst(RegExp('^https?://'), '');
    final address = bare.contains('/') || start.isEmpty ? bare : '$start$bare';
    if (Uri.tryParse('https://$address') case final uri?) links[label] = uri;
  }
  return links;
}
