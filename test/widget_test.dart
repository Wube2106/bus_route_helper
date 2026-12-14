import 'package:bus_route_helper/features/routes/presentation/providers.dart';
import 'package:bus_route_helper/main.dart';

import 'helpers/seeded_database.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app starts on the Home screen', (tester) async {
    final database = await createSeededTestDatabase();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
        child: const BusRouteHelperApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Where are you going today?'), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    await database.close();
  });
}
