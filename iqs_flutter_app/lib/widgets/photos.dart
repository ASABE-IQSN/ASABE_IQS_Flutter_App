import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../core/theme.dart';
import '../data/photo.dart';

/// A photo cropped to fill its box. Shows a plain box until it arrives.
class PhotoImage extends StatelessWidget {
  const PhotoImage(this.photo, {super.key, this.width, this.height, this.radius = 0, this.large = false, this.icon = true});

  final Photo? photo;
  final double? width, height;
  final double radius;
  final bool large, icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget empty({bool showIcon = false}) => ColoredBox(
          color: c.placeholder,
          child: showIcon && icon
              ? Center(child: Icon(Icons.agriculture_outlined, color: c.muted.withValues(alpha: .5), size: (height ?? 80) * .5))
              : null,
        );
    final image = photo == null
        ? empty(showIcon: true)
        : CachedNetworkImage(
            imageUrl: large ? photo!.large : photo!.thumb,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            // Decode small pictures small, so long lists stay smooth.
            memCacheWidth: large ? 1600 : 600,
            fadeInDuration: const Duration(milliseconds: 150),
            placeholder: (_, _) => empty(),
            errorWidget: (_, _, _) => empty(showIcon: true),
          );
    return SizedBox(
      width: width,
      height: height,
      child: radius == 0 ? image : ClipRRect(borderRadius: BorderRadius.circular(radius), child: image),
    );
  }
}

/// A row of photos that scrolls sideways and opens the viewer.
class PhotoStrip extends StatelessWidget {
  const PhotoStrip(this.photos, {super.key});
  final List<Photo> photos;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 160,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: photos.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, i) => TappablePhoto(photos, i, width: 220),
        ),
      );
}

/// A photo that opens full screen, with the rest of [photos] a swipe away.
class TappablePhoto extends StatelessWidget {
  const TappablePhoto(this.photos, this.index, {super.key, this.width, this.radius = 8});

  final List<Photo> photos;
  final int index;
  final double? width;
  final double radius;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: photos[index].caption.isEmpty ? 'Photo ${index + 1}' : photos[index].caption,
        child: GestureDetector(
          onTap: () => openPhotos(context, photos, index),
          child: PhotoImage(photos[index], width: width, radius: radius),
        ),
      );
}

void openPhotos(BuildContext context, List<Photo> photos, int index) {
  Navigator.of(context, rootNavigator: true).push(PageRouteBuilder<void>(
    opaque: false,
    transitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (_, animation, _) =>
        FadeTransition(opacity: animation, child: PhotoViewer(photos: photos, start: index)),
  ));
}

/// Full screen: swipe between photos, pinch or double tap to zoom, swipe down to close.
class PhotoViewer extends StatefulWidget {
  const PhotoViewer({super.key, required this.photos, required this.start});
  final List<Photo> photos;
  final int start;

  @override
  State<PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<PhotoViewer> {
  late final _pages = PageController(initialPage: widget.start);
  late int _index = widget.start;
  final _zoom = TransformationController();
  bool _zoomed = false;
  double _drag = 0;
  Offset _tap = Offset.zero;

  @override
  void initState() {
    super.initState();
    _zoom.addListener(() {
      final zoomed = _zoom.value.getMaxScaleOnAxis() > 1.01;
      if (zoomed != _zoomed) setState(() => _zoomed = zoomed);
    });
  }

  @override
  void dispose() {
    _pages.dispose();
    _zoom.dispose();
    super.dispose();
  }

  void _toggleZoom() {
    _zoom.value = _zoomed
        ? Matrix4.identity()
        : (Matrix4.identity()
          ..translateByDouble(-_tap.dx * 1.5, -_tap.dy * 1.5, 0, 1)
          ..scaleByDouble(2.5, 2.5, 1, 1));
  }

  Future<void> _share() async {
    HapticFeedback.lightImpact();
    final box = context.findRenderObject()! as RenderBox;
    await SharePlus.instance.share(ShareParams(
      uri: Uri.parse(widget.photos[_index].full),
      sharePositionOrigin: Rect.fromLTWH(box.size.width - 60, 40, 40, 40), // iPad needs a spot to point at.
    ));
  }

  @override
  Widget build(BuildContext context) {
    final photo = widget.photos[_index];
    final fade = (1 - _drag.abs() / 400).clamp(.3, 1.0);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Material(
        color: Colors.black.withValues(alpha: fade),
        child: Stack(children: [
          GestureDetector(
            onDoubleTapDown: (d) => _tap = d.localPosition,
            onDoubleTap: _toggleZoom,
            onVerticalDragUpdate: _zoomed ? null : (d) => setState(() => _drag += d.delta.dy),
            onVerticalDragEnd: _zoomed
                ? null
                : (d) {
                    if (_drag.abs() > 100 || d.velocity.pixelsPerSecond.dy.abs() > 700) {
                      Navigator.pop(context);
                    } else {
                      setState(() => _drag = 0);
                    }
                  },
            child: Transform.translate(
              offset: Offset(0, _drag),
              child: PageView.builder(
                controller: _pages,
                physics: _zoomed ? const NeverScrollableScrollPhysics() : null,
                itemCount: widget.photos.length,
                onPageChanged: (i) => setState(() {
                  _index = i;
                  _zoom.value = Matrix4.identity();
                }),
                itemBuilder: (_, i) {
                  final picture = Center(
                    child: CachedNetworkImage(
                      imageUrl: widget.photos[i].large,
                      fit: BoxFit.contain,
                      width: double.infinity,
                      height: double.infinity,
                      // The small one is usually on the phone already.
                      placeholder: (_, _) => CachedNetworkImage(
                        imageUrl: widget.photos[i].thumb,
                        fit: BoxFit.contain,
                        errorWidget: (_, _, _) => const SizedBox.shrink(),
                      ),
                      errorWidget: (_, _, _) => const Center(
                        child: Text("Couldn't load this photo", style: TextStyle(color: Colors.white70)),
                      ),
                    ),
                  );
                  return i == _index
                      ? InteractiveViewer(transformationController: _zoom, maxScale: 6, panEnabled: _zoomed, child: picture)
                      : picture;
                },
              ),
            ),
          ),
          SafeArea(
            child: IconTheme(
              data: const IconThemeData(color: Colors.white),
              child: Row(children: [
                IconButton(
                    tooltip: 'Close',
                    color: Colors.white,
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context)),
                Expanded(
                  child: Text(
                    widget.photos.length > 1 ? '${_index + 1} of ${widget.photos.length}' : '',
                    textAlign: TextAlign.center,
                    style: context.text.titleSmall?.copyWith(color: Colors.white),
                  ),
                ),
                IconButton(
                    tooltip: 'Share', color: Colors.white, icon: Icon(Icons.adaptive.share), onPressed: _share),
              ]),
            ),
          ),
          if (photo.caption.isNotEmpty && !_zoomed)
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                width: double.infinity,
                color: Colors.black54,
                padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + MediaQuery.paddingOf(context).bottom),
                child: Text(photo.caption, style: context.text.bodyMedium?.copyWith(color: Colors.white)),
              ),
            ),
        ]),
      ),
    );
  }
}
