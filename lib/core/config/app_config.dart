/// Configuration fournie à la compilation par `--dart-define-from-file`.
class AppConfig {
  const AppConfig({
    required this.environment,
    required this.apiBaseUrl,
    required this.mapTileUrl,
  });

  factory AppConfig.fromEnvironment() {
    const config = AppConfig(
      environment: String.fromEnvironment('APP_ENV', defaultValue: 'dev'),
      apiBaseUrl: String.fromEnvironment('API_BASE_URL'),
      mapTileUrl: String.fromEnvironment(
        'MAP_TILE_URL',
        defaultValue: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      ),
    );
    config.validate();
    return config;
  }

  final String environment;
  final String apiBaseUrl;
  final String mapTileUrl;

  bool get isDev => environment == 'dev';

  void validate() {
    final uri = Uri.tryParse(apiBaseUrl);
    if (uri == null || uri.host.isEmpty) {
      throw StateError(
        'API_BASE_URL manquante : lancez avec '
        '--dart-define-from-file=config/dev.json',
      );
    }
    if (!isDev && uri.scheme != 'https') {
      throw StateError('HTTPS est obligatoire hors développement.');
    }
  }
}
