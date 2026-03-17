class AppConfig {
  /// Django REST API base URL
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    //defaultValue: 'http://10.0.2.2:9001/api/v1', // Android emulator -> host
    defaultValue: 'https://iqsconnect.org/api/v1',
  );

  /// Flask SSE / Live API base URL
  static const liveApiBaseUrl = String.fromEnvironment(
    'LIVE_API_BASE_URL',
    //defaultValue: 'http://10.0.2.2:9002/api', // Android emulator -> host
    defaultValue: 'https://api.iqsconnect.org/api',
  );

  /// Base URL for static files (photos, etc.)
  static const staticBaseUrl = String.fromEnvironment(
    'STATIC_BASE_URL',
    //defaultValue: 'http://10.0.2.2:9001/static',
    defaultValue: 'https://iqsconnect.org/static',
  );

  /// Resolve a photo URL: if it's already absolute, return as-is;
  /// otherwise prepend staticBaseUrl.
  static String resolvePhotoUrl(String? link) {
    if (link == null || link.isEmpty) return '';
    if (link.startsWith('http://') || link.startsWith('https://')) return link;
    return '$staticBaseUrl/${link.replaceAll(RegExp(r'^/+'), '')}';
  }
}
