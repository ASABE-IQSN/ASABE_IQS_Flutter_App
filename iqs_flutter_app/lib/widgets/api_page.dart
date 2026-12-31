import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../data/api.dart';

/// Shows one answer from the API as a scrolling page: placeholders while the
/// first one loads, a note when it is old, and pull down to refresh.
class ApiPage extends ConsumerWidget {
  const ApiPage(this.path, {super.key, required this.slivers, this.header = const [], this.controller, this.loading});

  final String path;

  /// Always shown above the page's own content.
  final List<Widget> header;
  final List<Widget> Function(Page page) slivers;
  final ScrollController? controller;
  final Widget? loading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = ref.watch(pageProvider(path));
    Future<void> refresh() => ref.read(pageProvider(path).notifier).refresh();
    return RefreshIndicator.adaptive(
      onRefresh: refresh,
      child: CustomScrollView(
        controller: controller,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          ...header,
          ...switch (page) {
            AsyncValue(value: final page?) => [
                if (page.failed) SliverToBoxAdapter(child: OldNote(page.at)),
                ...slivers(page),
              ],
            AsyncValue(hasError: true) => [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Message(
                    icon: Icons.cloud_off_outlined,
                    title: "Couldn't load this",
                    body: 'Check your connection, then try again.',
                    action: FilledButton(
                      onPressed: () => ref.invalidate(pageProvider(path)),
                      child: const Text('Try again'),
                    ),
                  ),
                ),
              ],
            _ => [SliverToBoxAdapter(child: loading ?? const RowsLoading())],
          },
          SliverPadding(padding: EdgeInsets.only(bottom: 24 + MediaQuery.paddingOf(context).bottom)),
        ],
      ),
    );
  }
}

class OldNote extends StatelessWidget {
  const OldNote(this.at, {super.key});
  final DateTime at;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Row(children: [
          Icon(Icons.cloud_off_outlined, size: 16, color: context.colors.muted),
          const SizedBox(width: 8),
          Expanded(child: Text('No connection. Updated ${ago(at)}', style: context.text.bodySmall)),
        ]),
      );
}

class Message extends StatelessWidget {
  const Message({super.key, required this.icon, required this.title, this.body, this.action});

  final IconData icon;
  final String title;
  final String? body;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: 40, color: context.colors.muted),
          const SizedBox(height: 12),
          Text(title, style: context.text.headlineSmall, textAlign: TextAlign.center),
          if (body != null) ...[
            const SizedBox(height: 4),
            Text(body!, style: context.text.bodyMedium, textAlign: TextAlign.center),
          ],
          if (action != null) ...[const SizedBox(height: 16), action!],
        ]),
      );
}

/// Grey boxes where a list is about to be.
class RowsLoading extends StatelessWidget {
  const RowsLoading({super.key, this.rows = 8});
  final int rows;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            for (var i = 0; i < rows; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Row(children: [
                  const Blank(width: 48, height: 48),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Blank(width: 120.0 + 30 * (i % 3), height: 14),
                      const SizedBox(height: 8),
                      const Blank(width: 80, height: 10),
                    ]),
                  ),
                ]),
              ),
          ]),
        ),
      );
}

class Blank extends StatelessWidget {
  const Blank({super.key, this.width, this.height});
  final double? width, height;

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(color: context.colors.placeholder, borderRadius: BorderRadius.circular(4)),
      );
}
