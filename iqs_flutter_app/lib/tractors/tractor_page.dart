import 'package:material_ui/material_ui.dart' hide Page;
import 'package:go_router/go_router.dart';

import '../core/theme.dart';
import '../data/api.dart';
import '../data/photo.dart';
import '../widgets/api_page.dart';
import '../widgets/common.dart';
import '../widgets/photos.dart';

class TractorPage extends StatelessWidget {
  const TractorPage(this.tractorId, {super.key});
  final int tractorId;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Tractor')),
        body: ApiPage('tractors/$tractorId/', slivers: (page) => _content(context, page.map)),
      );

  List<Widget> _content(BuildContext context, Json tractor) {
    final main = Photo.of(tractor);
    final photos = [
      ?main,
      for (final photo in Photo.all(tractor['media'])) if (photo.full != main?.full) photo,
    ];
    final info = tractor['info'] as Json? ?? const {};
    final team = tractor['original_team'] as Json?;
    final usages = (tractor['usages'] as List? ?? []).cast<Json>();
    return [
      SliverList.list(children: [
        if (photos.isNotEmpty) HeroPhoto(photos),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(info['nickname'] as String? ?? tractor['tractor_name'] as String? ?? 'Tractor',
                style: context.text.headlineMedium),
            Text([if (info['nickname'] != null) tractor['tractor_name'], tractor['year']].nonNulls.join(' · '),
                style: context.text.bodyMedium),
            if (info['bio'] case final String bio) ...[
              const SizedBox(height: 8),
              Text(bio, style: context.text.bodyLarge),
            ],
          ]),
        ),
        if (team != null) ...[
          const SectionTitle('Built by'),
          RowsCard(children: [
            TeamRow(
              teamId: team['team_id'] as int,
              name: team['team_name'] as String,
              onTap: () => context.openTeam(team['team_id']),
            ),
          ]),
        ],
        if (usages.isNotEmpty) ...[
          const SectionTitle('Where it has run'),
          RowsCard(children: [
            for (final use in usages)
              ListTile(
                title: Text(use['event_name'] as String),
                subtitle: Text(use['team_name'] as String),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/teams/${use['team_id']}/events/${use['event_id']}'),
              ),
          ]),
        ],
        if (photos.length > 1) const SectionTitle('Photos'),
      ]),
      if (photos.length > 1) PhotoGrid(photos),
    ];
  }
}

class HeroPhoto extends StatelessWidget {
  const HeroPhoto(this.photos, {super.key});
  final List<Photo> photos;

  @override
  Widget build(BuildContext context) => AspectRatio(
        aspectRatio: 4 / 3,
        child: GestureDetector(
          onTap: () => openPhotos(context, photos, 0),
          child: PhotoImage(photos.first, large: true),
        ),
      );
}

class PhotoGrid extends StatelessWidget {
  const PhotoGrid(this.photos, {super.key});
  final List<Photo> photos;

  @override
  Widget build(BuildContext context) => SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverGrid.builder(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220, childAspectRatio: 4 / 3, mainAxisSpacing: 8, crossAxisSpacing: 8),
          itemCount: photos.length,
          itemBuilder: (_, i) => TappablePhoto(photos, i),
        ),
      );
}
