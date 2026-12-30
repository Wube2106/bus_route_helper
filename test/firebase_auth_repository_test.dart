import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bus_route_helper/features/auth/data/firebase_auth_repository.dart';
import 'package:bus_route_helper/features/auth/domain/auth_repository.dart';

class _FailingFirebaseAuth extends Fake implements FirebaseAuth {
  _FailingFirebaseAuth(this.code);

  final String code;

  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async => throw FirebaseAuthException(code: code);

  @override
  Future<UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async => throw FirebaseAuthException(code: code);
}

void main() {
  group('FirebaseAuthRepository', () {
    test('signs in and returns the Firebase user', () async {
      final mockUser = MockUser(uid: 'user-123', email: 'test@example.com');
      final auth = MockFirebaseAuth(mockUser: mockUser);
      final repository = FirebaseAuthRepository(auth);

      final user = await repository.signIn('test@example.com', 'password123');

      expect(user.uid, 'user-123');
      expect(user.email, 'test@example.com');
    });

    test('registers a user and returns their details', () async {
      final auth = MockFirebaseAuth();
      final repository = FirebaseAuthRepository(auth);

      final user = await repository.register('new@example.com', 'password123');

      expect(user.uid, isNotEmpty);
      expect(user.email, 'new@example.com');
    });

    test('trims email before signing in', () async {
      final mockUser = MockUser(uid: 'user-123', email: 'test@example.com');
      final auth = MockFirebaseAuth(mockUser: mockUser);
      final repository = FirebaseAuthRepository(auth);

      final user = await repository.signIn(
        '  test@example.com  ',
        'password123',
      );

      expect(user.email, 'test@example.com');
    });

    test('signs out the current user', () async {
      final mockUser = MockUser(uid: 'user-123', email: 'test@example.com');
      final auth = MockFirebaseAuth(signedIn: true, mockUser: mockUser);
      final repository = FirebaseAuthRepository(auth);

      await repository.signOut();

      expect(auth.currentUser, isNull);
    });

    test('maps invalid credentials to a clear sign-in message', () async {
      final repository = FirebaseAuthRepository(
        _FailingFirebaseAuth('invalid-credential'),
      );

      await expectLater(
        repository.signIn('test@example.com', 'wrong-password'),
        throwsA(
          isA<AuthException>().having(
            (error) => error.message,
            'message',
            'Invalid email or password.',
          ),
        ),
      );
    });

    test('maps duplicate email to a clear registration message', () async {
      final repository = FirebaseAuthRepository(
        _FailingFirebaseAuth('email-already-in-use'),
      );

      await expectLater(
        repository.register('test@example.com', 'password123'),
        throwsA(
          isA<AuthException>().having(
            (error) => error.message,
            'message',
            'An account already exists with this email.',
          ),
        ),
      );
    });
  });
}
