import 'package:shared_preferences/shared_preferences.dart';

import '../../data/api/api_constants.dart';

enum ServerMode {
  cloud,
  local,
}

class ServerConfig {
  static const String _keyMode = 'server_mode';
  static const String _keyCloudUrl = 'cloud_server_url';
  static const String _keyLocalUrl = 'local_server_url';

  final ServerMode mode;
  final String cloudUrl;
  final String localUrl;

  const ServerConfig({
    required this.mode,
    required this.cloudUrl,
    required this.localUrl,
  });

  String get activeUrl {
    switch (mode) {
      case ServerMode.cloud:
        return cloudUrl;
      case ServerMode.local:
        return localUrl;
    }
  }

  static Future<ServerConfig> load(SharedPreferences prefs) async {
    final modeName = prefs.getString(_keyMode);
    final mode = modeName == 'cloud' ? ServerMode.cloud : ServerMode.local;

    final cloudUrl = prefs.getString(_keyCloudUrl) ??
        ApiConstants.defaultBaseUrl;
    final localUrl = prefs.getString(_keyLocalUrl) ??
        ApiConstants.defaultBaseUrl;

    return ServerConfig(
      mode: mode,
      cloudUrl: cloudUrl,
      localUrl: localUrl,
    );
  }

  static Future<ServerConfig> save({
    required SharedPreferences prefs,
    required ServerMode mode,
    required String url,
  }) async {
    final normalized = normalizeUrl(url);
    validateUrl(normalized);

    final current = await load(prefs);
    final updatedCloudUrl =
        mode == ServerMode.cloud ? normalized : current.cloudUrl;
    final updatedLocalUrl =
        mode == ServerMode.local ? normalized : current.localUrl;

    await prefs.setString(_keyMode, mode.name);
    await prefs.setString(_keyCloudUrl, updatedCloudUrl);
    await prefs.setString(_keyLocalUrl, updatedLocalUrl);

    return ServerConfig(
      mode: mode,
      cloudUrl: updatedCloudUrl,
      localUrl: updatedLocalUrl,
    );
  }

  static String normalizeUrl(String url) {
    return url.trim().replaceAll(RegExp(r'/+$'), '');
  }

  static void validateUrl(String url) {
    if (url.isEmpty) {
      throw FormatException('服务器地址不能为空');
    }

    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      throw FormatException('请输入有效的服务器地址');
    }

    if (uri.scheme != 'http' && uri.scheme != 'https') {
      throw FormatException('仅支持 http 或 https 协议');
    }
  }

  static Uri buildHealthCheckUrl(String baseUrl) {
    final uri = Uri.parse(normalizeUrl(baseUrl));
    return uri.replace(path: '/health', query: null, fragment: null);
  }
}
