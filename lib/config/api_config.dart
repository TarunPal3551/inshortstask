/**
 * Created by TARUN PAL
 */

class ApiConfig {
  static const String _placeholderKey = 'fbad34fb7c434887518d80064162d1f7';

  /// Supply your TMDB API key via `--dart-define=TMDB_API_KEY=xxxx`
  /// or by replacing [_placeholderKey] below.
  static const String apiKey = String.fromEnvironment(
    'TMDB_API_KEY',
    defaultValue: _placeholderKey,
  );

  static const String baseUrl = 'https://api.themoviedb.org/3/';
  static const String imageBaseUrl = 'https://image.tmdb.org/t/p/';

  static bool get hasValidKey =>
      apiKey.isNotEmpty && apiKey != _placeholderKey;
}

