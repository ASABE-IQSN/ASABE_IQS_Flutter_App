import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../core/theme.dart';
import '../data/photo.dart';
import 'photos.dart';

/// A YouTube video. Shows a picture until someone presses play, so that opening
/// a page doesn't load a player nobody asked for. Turning the phone fills the screen.
class VideoBox extends StatefulWidget {
  const VideoBox({super.key, required this.videoId, required this.label, this.photo, this.live = false});

  final String videoId, label;
  final Photo? photo;

  /// A live stream runs behind the numbers, which is worth a note.
  final bool live;

  @override
  State<VideoBox> createState() => _VideoBoxState();
}

class _VideoBoxState extends State<VideoBox> {
  YoutubePlayerController? _player;

  void _play() => setState(() {
        _player = YoutubePlayerController.fromVideoId(
          videoId: widget.videoId,
          autoPlay: true,
          params: const YoutubePlayerParams(showFullscreenButton: true, strictRelatedVideos: true),
        );
      });

  @override
  void didUpdateWidget(VideoBox old) {
    super.didUpdateWidget(old);
    if (old.videoId != widget.videoId) _player?.loadVideoById(videoId: widget.videoId);
  }

  @override
  void dispose() {
    _player?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_player case final player?) {
      return Column(mainAxisSize: MainAxisSize.min, children: [
        YoutubePlayer(controller: player, backgroundColor: Colors.black),
        if (widget.live)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
            child: Text('The video runs several seconds behind the numbers.', style: context.text.bodySmall),
          ),
      ]);
    }
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Semantics(
        button: true,
        label: widget.label,
        excludeSemantics: true,
        child: GestureDetector(
          onTap: _play,
          onLongPress: () => launchUrl(Uri.parse('https://www.youtube.com/watch?v=${widget.videoId}'),
              mode: LaunchMode.externalApplication),
          child: Stack(fit: StackFit.expand, children: [
            if (widget.photo == null)
              const ColoredBox(color: IqsColors.navy)
            else
              PhotoImage(widget.photo, large: true, icon: false),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x33001430), Color(0xD9001430)],
                ),
              ),
            ),
            const Center(
              child: DecoratedBox(
                decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Icon(Icons.play_arrow_rounded, size: 40, color: IqsColors.navy),
                ),
              ),
            ),
            Positioned(
              left: 16,
              bottom: 12,
              right: 16,
              child: Text(widget.label, style: context.text.titleMedium?.copyWith(color: Colors.white)),
            ),
          ]),
        ),
      ),
    );
  }
}
