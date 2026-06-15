class AppConfig {
  static const String _apiBaseUrls = String.fromEnvironment(
    'API_BASE_URLS',
    defaultValue: '',
  );

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    // Override with --dart-define=API_BASE_URL=... when switching networks.
    // Default targets the laptop backend through adb reverse while using a USB device.
    defaultValue: 'http://127.0.0.1:8080',
  );

  static List<String> get apiBaseUrls {
    final configuredUrls = _apiBaseUrls.trim().isEmpty
        ? [apiBaseUrl, 'http://172.16.96.143:8080']
        : _apiBaseUrls.split(',');

    return {
      for (final url in configuredUrls)
        if (url.trim().isNotEmpty) url.trim(),
    }.toList(growable: false);
  }

  static const Duration apiTimeout = Duration(seconds: 30);

  static const bool enableLogging = bool.fromEnvironment(
    'DEBUG_API',
    defaultValue: false,
  );
}
