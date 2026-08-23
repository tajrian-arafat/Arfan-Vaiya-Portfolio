class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8000',
  );

  static const String adminUiUrl = String.fromEnvironment(
    'ADMIN_UI_URL',
    defaultValue: '',
  );

  static const bool isAdminApp = bool.fromEnvironment('ADMIN_APP', defaultValue: false);

  static String resolveAdminUiUrl() {
    if (adminUiUrl.isNotEmpty) return adminUiUrl;
    final base = apiBaseUrl.endsWith('/') ? apiBaseUrl.substring(0, apiBaseUrl.length - 1) : apiBaseUrl;
    return '$base/admin-ui/';
  }
}

