import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show appFlavor;

enum EnvironmentName { development, production }

/// Selects an environment before Firebase or network clients are initialized.
class AppEnvironment {
  const AppEnvironment._(this.name, this.apiBaseUrl, this.emulatorHost);

  final EnvironmentName name;
  final String apiBaseUrl;
  final String emulatorHost;
  bool get isDevelopment => name == EnvironmentName.development;

  static AppEnvironment resolve({
    String? flavor,
    String explicitName = '',
    String apiUrl = '',
    String emulatorHost = '',
    bool android = false,
  }) {
    if (flavor != null &&
        flavor.isNotEmpty &&
        explicitName.isNotEmpty &&
        flavor != explicitName) {
      throw StateError('Flutter flavor and APP_ENV must agree.');
    }
    final selected = flavor?.isNotEmpty == true
        ? flavor!
        : explicitName.isEmpty
        ? 'development'
        : explicitName;
    final name = switch (selected) {
      'development' => EnvironmentName.development,
      'production' => EnvironmentName.production,
      _ => throw StateError('Unknown application environment.'),
    };
    final host = emulatorHost.isNotEmpty
        ? emulatorHost
        : (android ? '10.0.2.2' : '127.0.0.1');
    if (name == EnvironmentName.development && !_localHost(host)) {
      throw StateError('Development emulators must use a local address.');
    }
    final url = apiUrl.isNotEmpty
        ? apiUrl
        : (name == EnvironmentName.development
              ? Uri(scheme: 'http', host: host, port: 18000).toString()
              : '');
    final uri = Uri.tryParse(url);
    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        (name == EnvironmentName.development
            ? uri.scheme != 'http' || !_localHost(uri.host)
            : uri.scheme != 'https' || _notPublicHost(uri.host))) {
      throw StateError(
        name == EnvironmentName.development
            ? 'Development requires a local HTTP API address.'
            : 'Production requires a public HTTPS API_BASE_URL.',
      );
    }
    return AppEnvironment._(name, url.replaceFirst(RegExp(r'/$'), ''), host);
  }

  static bool _localHost(String host) {
    final value = host.toLowerCase();
    if (value == 'localhost' || value == '::1') return true;
    final parts = value.split('.').map(int.tryParse).toList();
    if (parts.length != 4 || parts.any((p) => p == null || p < 0 || p > 255)) {
      return false;
    }
    return parts[0] == 127 ||
        parts[0] == 10 ||
        (parts[0] == 192 && parts[1] == 168) ||
        (parts[0] == 172 && parts[1]! >= 16 && parts[1]! <= 31);
  }

  static bool _notPublicHost(String host) {
    final value = host.toLowerCase();
    return _localHost(value) ||
        value.contains(':') ||
        value.endsWith('.localhost') ||
        value.endsWith('.local') ||
        value.startsWith('0.') ||
        value.startsWith('169.254.');
  }

  static final current = resolve(
    flavor: appFlavor,
    explicitName: const String.fromEnvironment('APP_ENV'),
    apiUrl: const String.fromEnvironment('API_BASE_URL'),
    emulatorHost: const String.fromEnvironment('EMULATOR_HOST'),
    android: !kIsWeb && defaultTargetPlatform == TargetPlatform.android,
  );
}
