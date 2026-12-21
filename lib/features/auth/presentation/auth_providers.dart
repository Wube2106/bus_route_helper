import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/firebase_auth_repository.dart';
import '../domain/app_user.dart';
import '../domain/auth_repository.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>(
  (ref) => FirebaseAuth.instance,
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FirebaseAuthRepository(ref.watch(firebaseAuthProvider)),
);

class AuthNotifier extends Notifier<AppUser?> {
  AppUser? _mapUser(User? user) {
    if (user == null) return null;

    return AppUser(
      uid: user.uid,
      email: user.email ?? '',
    );
  }

  @override
  AppUser? build() {
    final auth = ref.watch(firebaseAuthProvider);

    final subscription = auth.authStateChanges().listen((user) {
      state = _mapUser(user);
    });

    ref.onDispose(subscription.cancel);

    return _mapUser(auth.currentUser);
  }

  Future<void> signIn(String email, String password) async {
    state = await ref.read(authRepositoryProvider).signIn(email, password);
  }

  Future<void> register(String email, String password) async {
    state = await ref.read(authRepositoryProvider).register(email, password);
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    state = null;
  }
}

final authStateProvider = NotifierProvider<AuthNotifier, AppUser?>(
  AuthNotifier.new,
);
