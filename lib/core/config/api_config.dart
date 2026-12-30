import 'app_environment.dart';

/// The selected environment supplies the backend address.
class ApiConfig {
  ApiConfig._();

  static String get baseUrl => AppEnvironment.current.apiBaseUrl;
}
