import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bus_route_helper/features/auth/data/firebase_auth_repository.dart';

void main() {
  group('FirebaseAuthRepository', () {
    test('signs in and returns the Firebase user', () async {
      final mockUser = MockUser(
        uid: 'user-123',
        email: 'test@example.com',
      );
      final auth = MockFirebaseAuth(mockUser: mockUser);
      final repository = FirebaseAuthRepository(auth);

      final user = await repository.signIn(
        'test@example.com',
        'password123',
      );

      expect(user.uid, 'user-123');
      expect(user.email, 'test@example.com');
    });

    test('registers a user and returns their details', () async {
      final auth = MockFirebaseAuth();
      final repository = FirebaseAuthRepository(auth);

      final user = await repository.register(
        'new@example.com',
        'password123',
      );

      expect(user.uid, isNotEmpty);
      expect(user.email, 'new@example.com');
    });

    test('trims email before signing in', () async {
      final mockUser = MockUser(
        uid: 'user-123',
        email: 'test@example.com',
      );
      final auth = MockFirebaseAuth(mockUser: mockUser);
      final repository = FirebaseAuthRepository(auth);

      final user = await repository.signIn(
        '  test@example.com  ',
        'password123',
      );

      expect(user.email, 'test@example.com');
    });

    test('signs out the current user', () async {
      final mockUser = MockUser(
        uid: 'user-123',
        email: 'test@example.com',
      );
      final auth = MockFirebaseAuth(
        signedIn: true,
        mockUser: mockUser,
      );
      final repository = FirebaseAuthRepository(auth);

      await repository.signOut();

      expect(auth.currentUser, isNull);
    });
  });
}
