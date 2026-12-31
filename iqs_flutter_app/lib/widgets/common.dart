import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/theme.dart';
import '../data/photo.dart';
import '../data/store.dart';
import 'photos.dart';

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(16, 24, action == null ? 16 : 4, action == null ? 8 : 0),
        child: Row(children: [
          Expanded(
            child: Semantics(header: true, child: Text(title, style: context.text.headlineSmall)),
          ),
          if (action != null) TextButton(onPressed: onAction, child: Text(action!)),
        ]),
      );
}

/// A white box holding rows with lines between them.
class RowsCard extends StatelessWidget {
  const RowsCard({super.key, required this.children, this.margin = const EdgeInsets.symmetric(horizontal: 16)});

  final List<Widget> children;
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context) => Padding(
        padding: margin,
        child: Material(
          color: context.colors.card,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: cardRadius,
            side: BorderSide(color: context.colors.line),
          ),
          child: Column(children: [
            for (final (i, child) in children.indexed) ...[if (i > 0) const Divider(), child],
          ]),
        ),
      );
}

/// A team in a list of runs or results. Favorite teams have a gold star and edge.
class TeamRow extends ConsumerWidget {
  const TeamRow({
    super.key,
    required this.teamId,
    required this.name,
    this.rank,
    this.detail,
    this.value,
    this.photo,
    this.showPhoto = false,
    this.onTap,
  });

  final int? teamId;
  final String name;
  final int? rank;
  final String? detail, value;
  final Photo? photo;
  final bool showPhoto;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final favorite = ref.watch(favoritesProvider.select((f) => f.contains(teamId)));
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: favorite ? c.gold : Colors.transparent, width: 4)),
        ),
        padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
        child: Row(children: [
          if (rank != null)
            SizedBox(
              width: 32,
              child: Text('$rank',
                  textAlign: TextAlign.center,
                  style: context.text.titleMedium?.copyWith(color: rank! <= 3 ? c.heading : c.muted)),
            ),
          if (showPhoto) ...[
            const SizedBox(width: 4),
            PhotoImage(photo, width: 56, height: 42, radius: 4),
          ],
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(child: Text(name, style: context.text.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis)),
                if (favorite) ...[
                  const SizedBox(width: 6),
                  Icon(Icons.star_rounded, size: 18, color: c.gold, semanticLabel: 'Favorite'),
                ],
              ]),
              if (detail?.isNotEmpty ?? false) Text(detail!, style: context.text.bodySmall),
            ]),
          ),
          if (value != null) ...[
            const SizedBox(width: 12),
            Text(value!, style: context.text.titleMedium?.copyWith(fontFeatures: steadyDigits)),
          ],
        ]),
      ),
    );
  }
}

class FavoriteButton extends ConsumerWidget {
  const FavoriteButton(this.teamId, {super.key, this.color});
  final int teamId;
  final Color? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = ref.watch(favoritesProvider.select((f) => f.contains(teamId)));
    return IconButton(
      tooltip: on ? 'Remove from favorites' : 'Add to favorites',
      isSelected: on,
      icon: Icon(Icons.star_outline_rounded, color: color ?? context.colors.muted),
      selectedIcon: Icon(Icons.star_rounded, color: context.colors.gold),
      onPressed: () {
        HapticFeedback.selectionClick();
        ref.read(favoritesProvider.notifier).toggle(teamId);
      },
    );
  }
}

/// A row of choices where one is picked, scrolling sideways if it has to.
class Choices<T> extends StatelessWidget {
  const Choices({super.key, required this.options, required this.selected, required this.onSelected});

  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(spacing: 8, children: [
          for (final MapEntry(:key, :value) in options.entries)
            ChoiceChip(
              label: Text(value),
              selected: key == selected,
              onSelected: (_) {
                HapticFeedback.selectionClick();
                onSelected(key);
              },
            ),
        ]),
      );
}

class SearchBox extends StatefulWidget {
  const SearchBox({super.key, required this.hint, required this.onChanged});
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  State<SearchBox> createState() => _SearchBoxState();
}

class _SearchBoxState extends State<SearchBox> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
        child: TextField(
          controller: _text,
          onChanged: (text) => setState(() => widget.onChanged(text)),
          onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: widget.hint,
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _text.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear',
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() {
                      _text.clear();
                      widget.onChanged('');
                    }),
                  ),
          ),
        ),
      );
}

/// Whether every word of [search] is somewhere in [fields].
bool matches(String search, Iterable<Object?> fields) {
  final text = fields.nonNulls.join(' ').toLowerCase();
  return search.toLowerCase().split(' ').every(text.contains);
}

extension Open on BuildContext {
  void openRun(String kind, Object? id) => push('/runs/$kind/$id');
  void openTractor(Object? id) => push('/tractors/$id');
  void openTeam(Object? id) => push('/teams/$id');
}
