import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bus_route_helper/features/auth/presentation/auth_providers.dart';

void main() {
  group('AuthNotifier', () {
    test('starts with null when no user is signed in', () {
      final auth = MockFirebaseAuth();

      final container = ProviderContainer(
        overrides: [
          firebaseAuthProvider.overrideWithValue(auth),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(authStateProvider), isNull);
    });

    test('updates state after signing in', () async {
      final auth = MockFirebaseAuth(
        mockUser: MockUser(
          uid: 'user-123',
          email: 'test@example.com',
        ),
      );

      final container = ProviderContainer(
        overrides: [
          firebaseAuthProvider.overrideWithValue(auth),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(authStateProvider.notifier)
          .signIn('test@example.com', 'password123');

      final user = container.read(authStateProvider);

      expect(user, isNotNull);
      expect(user!.email, 'test@example.com');
      expect(user.uid, isNotEmpty);
    });

    test('updates state after registration', () async {
      final auth = MockFirebaseAuth();

      final container = ProviderContainer(
        overrides: [
          firebaseAuthProvider.overrideWithValue(auth),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(authStateProvider.notifier)
          .register('new@example.com', 'password123');

      final user = container.read(authStateProvider);

      expect(user, isNotNull);
      expect(user!.email, 'new@example.com');
    });

    test('clears state after signing out', () async {
      final auth = MockFirebaseAuth(
        signedIn: true,
        mockUser: MockUser(
          uid: 'user-123',
          email: 'test@example.com',
        ),
      );

      final container = ProviderContainer(
        overrides: [
          firebaseAuthProvider.overrideWithValue(auth),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(authStateProvider), isNotNull);

      await container.read(authStateProvider.notifier).signOut();

      expect(container.read(authStateProvider), isNull);
    });
  });
}
