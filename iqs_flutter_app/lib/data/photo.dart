import '../core/config.dart';
import 'api.dart';

/// A photo in the sizes the server made.
class Photo {
  const Photo({required this.thumb, required this.large, required this.full, this.caption = ''});

  final String thumb, large, full, caption;

  static String _address(String path) => path.startsWith('http') ? path : '${Config.siteUrl}$path';

  /// From anything with a `photo`, as the API sends it. A server from before
  /// `photo` existed only has the file's path, under one of [oldFields].
  static Photo? of(Json? row, {List<String> oldFields = const ['link', 'photo_path', 'primary_photo_url']}) {
    if (row == null) return null;
    final caption = row['caption'] as String? ?? '';
    final sizes = row['photo'];
    if (sizes is Json) {
      return Photo(
        thumb: _address(sizes['thumb'] as String),
        large: _address(sizes['large'] as String),
        full: _address(sizes['full'] as String),
        caption: caption,
      );
    }
    for (final field in oldFields) {
      final path = row[field];
      if (path is String && path.isNotEmpty) {
        final url = _address(path.startsWith('http') ? path : '/media/$path');
        return Photo(thumb: url, large: url, full: url, caption: caption);
      }
    }
    return null;
  }

  static List<Photo> all(Object? rows) =>
      [for (final row in (rows as List? ?? []).cast<Json>()) ?Photo.of(row)];
}
