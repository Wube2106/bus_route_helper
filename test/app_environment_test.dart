import 'package:bus_route_helper/core/config/app_environment.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('development stays on local services', () {
    final env = AppEnvironment.resolve(flavor: 'development', android: true);
    expect(env.apiBaseUrl, 'http://10.0.2.2:18000');
    expect(env.emulatorHost, '10.0.2.2');
    expect(
      () => AppEnvironment.resolve(
        flavor: 'development',
        apiUrl: 'https://example.com',
      ),
      throwsStateError,
    );
    expect(
      () => AppEnvironment.resolve(
        flavor: 'development',
        emulatorHost: 'example.com',
      ),
      throwsStateError,
    );
  });

  test('production requires an explicit public HTTPS endpoint', () {
    expect(
      () => AppEnvironment.resolve(flavor: 'production'),
      throwsStateError,
    );
    expect(
      () => AppEnvironment.resolve(
        flavor: 'production',
        apiUrl: 'http://127.0.0.1:18000',
      ),
      throwsStateError,
    );
    expect(
      () => AppEnvironment.resolve(
        flavor: 'production',
        apiUrl: 'https://localhost',
      ),
      throwsStateError,
    );
    final env = AppEnvironment.resolve(
      flavor: 'production',
      apiUrl: 'https://api.example.com',
    );
    expect(env.isDevelopment, false);
    expect(env.apiBaseUrl, 'https://api.example.com');
    expect(
      () => AppEnvironment.resolve(
        flavor: 'production',
        explicitName: 'development',
      ),
      throwsStateError,
    );
  });
}
