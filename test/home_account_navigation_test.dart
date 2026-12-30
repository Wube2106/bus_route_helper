import 'package:bus_route_helper/features/auth/domain/app_user.dart';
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

class _SignedOutAuthNotifier extends AuthNotifier {
  @override
  AppUser? build() => null;
}

class _SignedInAuthNotifier extends AuthNotifier {
  @override
  AppUser? build() =>
      const AppUser(uid: 'test-user', email: 'test@example.com');
}

void main() {
  Future<void> pumpTestApp(
    WidgetTester tester, {
    required String initialLocation,
    required AuthNotifier Function() authNotifier,
  }) async {
    final router = GoRouter(
      initialLocation: initialLocation,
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
          authStateProvider.overrideWith(authNotifier),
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
  }

  testWidgets('signed-out Home account button opens sign-in', (tester) async {
    await pumpTestApp(
      tester,
      initialLocation: '/',
      authNotifier: _SignedOutAuthNotifier.new,
    );

    expect(find.text('Where are you going today?'), findsOneWidget);
    expect(find.byKey(const Key('home_account_button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('home_account_button')));
    await tester.pumpAndSettle();

    expect(find.text('Sign in destination'), findsOneWidget);
  });

  testWidgets('signed-in Home account button opens Account', (tester) async {
    await pumpTestApp(
      tester,
      initialLocation: '/',
      authNotifier: _SignedInAuthNotifier.new,
    );

    await tester.tap(find.byKey(const Key('home_account_button')));
    await tester.pumpAndSettle();

    expect(find.text('Account details'), findsOneWidget);
    expect(find.text('test@example.com'), findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);
  });

  testWidgets('cancelling sign-out keeps the user on Account', (tester) async {
    await pumpTestApp(
      tester,
      initialLocation: '/account',
      authNotifier: _SignedInAuthNotifier.new,
    );

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Sign out?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('Account details'), findsOneWidget);
    expect(find.text('test@example.com'), findsOneWidget);
    expect(find.text('Sign out?'), findsNothing);
  });
}
