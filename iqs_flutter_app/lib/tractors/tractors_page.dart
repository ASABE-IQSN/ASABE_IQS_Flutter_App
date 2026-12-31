import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme.dart';
import '../data/api.dart';
import '../data/photo.dart';
import '../widgets/api_page.dart';
import '../widgets/common.dart';
import '../widgets/photos.dart';

class TractorsPage extends StatefulWidget {
  const TractorsPage({super.key, required this.scroll});
  final ScrollController scroll;

  @override
  State<TractorsPage> createState() => _TractorsPageState();
}

class _TractorsPageState extends State<TractorsPage> {
  bool _newest = false;
  String _search = '';

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Tractors')),
        body: Column(children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Choices(
              options: const {false: 'All tractors', true: 'New photos'},
              selected: _newest,
              onSelected: (newest) => setState(() => _newest = newest),
            ),
          ),
          if (!_newest) SearchBox(hint: 'Search by name, team or year', onChanged: (s) => setState(() => _search = s)),
          Expanded(child: _newest ? NewPhotos(scroll: widget.scroll) : _grid()),
        ]),
      );

  Widget _grid() => ApiPage(
        'tractors/',
        controller: widget.scroll,
        loading: const _GridLoading(),
        slivers: (page) {
          final found = page.list
              .where((t) => matches(_search, [t['tractor_name'], t['nickname'], t['original_team_name'], t['year']]))
              .toList();
          final pictured = [for (final t in found) if (Photo.of(t) case final photo?) (t, photo)];
          final rest = found.where((t) => Photo.of(t) == null).toList();
          return [
            if (found.isEmpty)
              const SliverToBoxAdapter(child: Message(icon: Icons.search_off, title: 'No tractors found')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              sliver: SliverGrid.builder(
                gridDelegate: _tiles,
                itemCount: pictured.length,
                itemBuilder: (context, i) => TractorTile(pictured[i].$1, pictured[i].$2),
              ),
            ),
            if (rest.isNotEmpty) ...[
              const SliverToBoxAdapter(child: SectionTitle('No photo yet')),
              SliverList.builder(
                itemCount: rest.length,
                itemBuilder: (context, i) => ListTile(
                  title: Text(_name(rest[i])),
                  subtitle: Text(_about(rest[i])),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.openTractor(rest[i]['tractor_id']),
                ),
              ),
            ],
          ];
        },
      );
}

const _tiles = SliverGridDelegateWithMaxCrossAxisExtent(
    maxCrossAxisExtent: 260, childAspectRatio: 1, mainAxisSpacing: 8, crossAxisSpacing: 8);

String _name(Json tractor) => tractor['nickname'] as String? ?? tractor['tractor_name'] as String? ?? 'Tractor';
String _about(Json tractor) => [tractor['original_team_name'], tractor['year']].nonNulls.join(' · ');

class TractorTile extends StatelessWidget {
  const TractorTile(this.tractor, this.photo, {super.key});
  final Json tractor;
  final Photo photo;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: GestureDetector(
          onTap: () => context.openTractor(tractor['tractor_id']),
          child: ClipRRect(
            borderRadius: cardRadius,
            child: Stack(fit: StackFit.expand, children: [
              PhotoImage(photo),
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(10, 28, 10, 8),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x00001430), Color(0xE6001430)],
                    ),
                  ),
                  child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(_name(tractor),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleMedium?.copyWith(color: Colors.white)),
                    Text(_about(tractor),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodySmall?.copyWith(color: Colors.white)),
                  ]),
                ),
              ),
            ]),
          ),
        ),
      );
}

class _GridLoading extends StatelessWidget {
  const _GridLoading();

  @override
  Widget build(BuildContext context) => GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        gridDelegate: _tiles,
        itemCount: 8,
        itemBuilder: (_, _) => const Blank(),
      );
}

/// Every photo, newest first, loading more as you scroll.
class NewPhotos extends ConsumerStatefulWidget {
  const NewPhotos({super.key, required this.scroll});
  final ScrollController scroll;

  @override
  ConsumerState<NewPhotos> createState() => _NewPhotosState();
}

class _NewPhotosState extends ConsumerState<NewPhotos> {
  int _pages = 1;

  @override
  Widget build(BuildContext context) => ApiPage(
        'photos/newest/?page=1',
        controller: widget.scroll,
        loading: const _GridLoading(),
        slivers: (first) {
          final loaded = [
            first,
            for (var i = 2; i <= _pages; i++) ?ref.watch(pageProvider('photos/newest/?page=$i')).value,
          ];
          // A photo added meanwhile pushes others onto the next page, so they can repeat.
          final rows = {
            for (final page in loaded)
              for (final row in (page.map['photos'] as List).cast<Json>())
                if (Photo.of(row) != null) row['id']: row,
          }.values.toList();
          final photos = [
            for (final row in rows)
              Photo.of({
                ...row,
                'caption': [row['caption'], row['team_name'], row['event_name']]
                    .whereType<String>()
                    .where((s) => s.isNotEmpty)
                    .toSet()
                    .join(' · '),
              })!,
          ];
          final more = loaded.length == _pages && loaded.last.map['next_page'] != null;
          return [
            if (photos.isEmpty)
              const SliverToBoxAdapter(child: Message(icon: Icons.photo_outlined, title: 'No photos yet')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 200, mainAxisSpacing: 4, crossAxisSpacing: 4),
                itemCount: photos.length,
                itemBuilder: (context, i) {
                  if (more && i >= photos.length - 9) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted && loaded.length == _pages) setState(() => _pages = loaded.length + 1);
                    });
                  }
                  return TappablePhoto(photos, i, radius: 2);
                },
              ),
            ),
          ];
        },
      );
}
