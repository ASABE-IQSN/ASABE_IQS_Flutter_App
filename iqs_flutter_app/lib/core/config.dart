class AppConfig {
  // Point this to your Django API origin
  // Example: https://internationalquarterscale.com
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:9000', // Android emulator -> host machine
  );
}
