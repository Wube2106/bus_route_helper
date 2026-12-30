import 'package:bus_route_helper/features/auth/domain/app_user.dart';
import 'package:bus_route_helper/features/auth/domain/auth_repository.dart';
import 'package:bus_route_helper/features/auth/presentation/account_screen.dart';
import 'package:bus_route_helper/features/auth/presentation/auth_providers.dart';
import 'package:bus_route_helper/features/preferences/presentation/preferences_bootstrap.dart';
import 'package:bus_route_helper/features/preferences/presentation/preferences_providers.dart';
import 'package:bus_route_helper/features/routes/domain/models.dart';
import 'package:bus_route_helper/features/routes/presentation/providers.dart';
import 'package:bus_route_helper/features/search/presentation/home_screen.dart';
import 'package:bus_route_helper/features/search/presentation/search_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class _SignedInAuthNotifier extends AuthNotifier {
  @override
  AppUser? build() =>
      const AppUser(uid: 'test-user', email: 'test@example.com');
}

class _FakeAuthRepository implements AuthRepository {
  int signOutCalls = 0;

  @override
  Future<AppUser> signIn(String email, String password) async {
    throw UnimplementedError();
  }

  @override
  Future<AppUser> register(String email, String password) async {
    throw UnimplementedError();
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
  }
}

void main() {
  testWidgets('confirming sign-out clears session and returns Home', (
    tester,
  ) async {
    final repository = _FakeAuthRepository();

    final router = GoRouter(
      initialLocation: '/account',
      routes: [
        GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
        GoRoute(
          path: '/account',
          builder: (context, state) => const AccountScreen(),
        ),
        GoRoute(
          path: '/saved/sign-in',
          builder: (context, state) =>
              const Scaffold(body: Text('Sign in destination')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWith(_SignedInAuthNotifier.new),
          authRepositoryProvider.overrideWithValue(repository),
          preferencesBootstrapProvider.overrideWithValue(
            const PreferencesBootstrap(lastSearch: null, transportFilter: null),
          ),
          allStopsProvider.overrideWith((ref) async => <Stop>[]),
          popularStopsProvider.overrideWith((ref) async => <Stop>[]),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Account details'), findsOneWidget);
    expect(find.text('test@example.com'), findsOneWidget);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Sign out?'), findsOneWidget);

    await tester.tap(find.text('Sign out').last);
    await tester.pumpAndSettle();

    expect(repository.signOutCalls, 1);
    expect(find.text('Where are you going today?'), findsOneWidget);
    expect(find.text('Account details'), findsNothing);
  });
}
