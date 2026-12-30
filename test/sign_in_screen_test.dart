import 'dart:async';

import 'package:bus_route_helper/features/auth/domain/app_user.dart';
import 'package:bus_route_helper/features/auth/domain/auth_repository.dart';
import 'package:bus_route_helper/features/auth/presentation/auth_providers.dart';
import 'package:bus_route_helper/features/auth/presentation/sign_in_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class _TestAuthNotifier extends AuthNotifier {
  String? action;
  String? email;
  String? password;
  Object? failure;
  Completer<void>? pending;

  @override
  AppUser? build() => null;

  @override
  Future<void> signIn(String email, String password) async {
    action = 'signIn';
    this.email = email;
    this.password = password;
    if (pending != null) await pending!.future;
    if (failure != null) throw failure!;
  }

  @override
  Future<void> register(String email, String password) async {
    action = 'register';
    this.email = email;
    this.password = password;
    if (pending != null) await pending!.future;
    if (failure != null) throw failure!;
  }
}

void main() {
  Future<void> pumpSignIn(
    WidgetTester tester,
    _TestAuthNotifier notifier,
  ) async {
    final router = GoRouter(
      initialLocation: '/saved/sign-in',
      routes: [
        GoRoute(
          path: '/saved/sign-in',
          builder: (context, state) => const SignInScreen(),
        ),
        GoRoute(
          path: '/saved',
          builder: (context, state) =>
              const Scaffold(body: Text('Saved Routes destination')),
        ),
      ],
    );

    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [authStateProvider.overrideWith(() => notifier)],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> enterValidCredentials(WidgetTester tester) async {
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      '  test@example.com  ',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'password123',
    );
  }

  testWidgets('validates email and password before authentication', (
    tester,
  ) async {
    final notifier = _TestAuthNotifier();
    await pumpSignIn(tester, notifier);

    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Enter your email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
    expect(notifier.action, isNull);
  });

  testWidgets('successful sign-in navigates to Saved Routes', (tester) async {
    final notifier = _TestAuthNotifier();
    await pumpSignIn(tester, notifier);

    await enterValidCredentials(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(notifier.action, 'signIn');
    expect(notifier.email, 'test@example.com');
    expect(notifier.password, 'password123');
    expect(find.text('Saved Routes destination'), findsOneWidget);
  });

  testWidgets('registration mode updates the title and buttons', (
    tester,
  ) async {
    final notifier = _TestAuthNotifier();
    await pumpSignIn(tester, notifier);

    expect(find.text('Sign in'), findsNWidgets(2));
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();

    expect(find.text('Create account'), findsNWidgets(2));
    expect(find.text('Already have an account? Sign in'), findsOneWidget);
    expect(find.text('Create an account'), findsNothing);

    await tester.tap(find.text('Already have an account? Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Sign in'), findsNWidgets(2));
    expect(find.text('Create an account'), findsOneWidget);
  });

  testWidgets('successful registration navigates to Saved Routes', (
    tester,
  ) async {
    final notifier = _TestAuthNotifier();
    await pumpSignIn(tester, notifier);

    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();

    await enterValidCredentials(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pumpAndSettle();

    expect(notifier.action, 'register');
    expect(notifier.email, 'test@example.com');
    expect(notifier.password, 'password123');
    expect(find.text('Saved Routes destination'), findsOneWidget);
  });

  testWidgets('authentication error is shown to the user', (tester) async {
    final notifier = _TestAuthNotifier()
      ..failure = const AuthException('Invalid credentials.');

    await pumpSignIn(tester, notifier);
    await enterValidCredentials(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Invalid credentials.'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Sign in'))
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('failed registration shows the error and re-enables the button', (
    tester,
  ) async {
    final notifier = _TestAuthNotifier()
      ..failure = const AuthException(
        'An account already exists with this email.',
      );

    await pumpSignIn(tester, notifier);
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();
    await enterValidCredentials(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pumpAndSettle();

    expect(
      find.text('An account already exists with this email.'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Create account'),
          )
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('unexpected authentication error shows generic message', (
    tester,
  ) async {
    final notifier = _TestAuthNotifier()
      ..failure = StateError('Unexpected failure');

    await pumpSignIn(tester, notifier);
    await enterValidCredentials(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(
      find.text('Something went wrong. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('Saved Routes destination'), findsNothing);
  });

  testWidgets('pending authentication displays loading and disables actions', (
    tester,
  ) async {
    final notifier = _TestAuthNotifier()..pending = Completer<void>();

    await pumpSignIn(tester, notifier);
    await enterValidCredentials(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    expect(
      tester
          .widget<OutlinedButton>(
            find.widgetWithText(OutlinedButton, 'Create an account'),
          )
          .onPressed,
      isNull,
    );

    notifier.pending!.complete();
    await tester.pumpAndSettle();

    expect(find.text('Saved Routes destination'), findsOneWidget);
  });
}
