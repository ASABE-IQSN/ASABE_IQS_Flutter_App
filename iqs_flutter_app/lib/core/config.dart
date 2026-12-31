/// Where the app gets its data. Point these at another server with
/// `--dart-define=SITE_URL=http://...` and `--dart-define=LIVE_URL=http://...`.
abstract final class Config {
  static const siteUrl = String.fromEnvironment(
    'SITE_URL',
    defaultValue: 'https://iqsconnect.org',
  );
  static const liveUrl = String.fromEnvironment(
    'LIVE_URL',
    defaultValue: 'https://api.iqsconnect.org',
  );
}
