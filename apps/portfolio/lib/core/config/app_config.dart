import 'package:flutter/foundation.dart';

class AppConfig {
  static const String _definedApiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8000',
  );

  static const String _definedAdminUiUrl = String.fromEnvironment(
    'ADMIN_UI_URL',
    defaultValue: '',
  );

  static const bool isAdminApp = bool.fromEnvironment('ADMIN_APP', defaultValue: false);

  /// When the Flutter apps are served from the backend (`/site/`, `/admin-ui/`),
  /// always call the same host. This keeps Cloudflare tunnels working even if
  /// the compiled dart-define still points at an old tunnel URL.
  static String get apiBaseUrl {
    if (kIsWeb) {
      final origin = Uri.base.origin;
      final path = Uri.base.path;
      if (origin.isNotEmpty && (path.startsWith('/site') || path.startsWith('/admin-ui'))) {
        return origin;
      }
    }
    return _definedApiBaseUrl.replaceAll(RegExp(r'/+$'), '');
  }

  static String resolveAdminUiUrl() {
    if (_definedAdminUiUrl.isNotEmpty) return _definedAdminUiUrl;
    return '${apiBaseUrl.replaceAll(RegExp(r'/+$'), '')}/admin-ui/';
  }
}
