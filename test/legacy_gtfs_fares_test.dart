import 'package:bus_route_helper/features/routes/data/database/app_database.dart';
import 'package:bus_route_helper/features/routes/data/database/database_seeder.dart';
import 'package:bus_route_helper/features/routes/data/drift_route_repository.dart';
import 'package:bus_route_helper/features/routes/data/gtfs_database_importer.dart';
import 'package:bus_route_helper/features/routes/data/gtfs_dataset.dart';
import 'package:bus_route_helper/features/routes/data/legacy_gtfs_fares.dart';
import 'package:bus_route_helper/features/routes/data/sample_data.dart';
import 'package:bus_route_helper/features/routes/domain/models.dart' as domain;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('matches exact IDs and transport type, preserving the legacy fare', () {
    final anbessa = matchLegacyFare(
      routeId: 'anbessa_fixture',
      type: domain.TransportType.anbessa,
      fromStopId: 'mexico',
      toStopId: 'megenagna',
    )!;
    final minibus = matchLegacyFare(
      routeId: 'minibus_fixture',
      type: domain.TransportType.minibus,
      fromStopId: 'mexico',
      toStopId: 'megenagna',
    )!;
    expect(anbessa.amountEtb, sampleFares[0].amountEtb);
    expect(anbessa.checkedOn, sampleFares[0].checkedOn);
    expect(minibus.amountEtb, sampleFares[6].amountEtb);
    expect(minibus.checkedOn, sampleFares[6].checkedOn);
    expect(
      matchLegacyFare(
        routeId: 'fixture',
        type: domain.TransportType.anbessa,
        fromStopId: 'megenagna',
        toStopId: 'mexico',
      ),
      isNull,
    );
    // Two different legacy Anbessa fares share these endpoints.
    expect(
      matchLegacyFare(
        routeId: 'fixture',
        type: domain.TransportType.anbessa,
        fromStopId: 'mexico',
        toStopId: 'ayertena',
      ),
      isNull,
    );
  });

  test(
    'imports and looks up exact fares on a synthetic matching fixture',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final stops = [
        for (final id in ['mexico', 'megenagna'])
          sampleStops.singleWhere((stop) => stop.id == id),
      ];
      final fixture = GtfsDataset([
        GtfsRouteData(
          id: 'fixture',
          name: 'Fixture',
          journey: 'Fixture',
          stops: [
            for (var i = 0; i < stops.length; i++)
              GtfsStopData(
                id: stops[i].id,
                name: stops[i].name,
                latitude: stops[i].latitude,
                longitude: stops[i].longitude,
                sequence: i,
              ),
          ],
          shapePoints: [],
        ),
      ]);
      await importGtfsDataset(
        db,
        fixture,
        fares: [
          for (final type in domain.TransportType.values)
            matchLegacyFare(
              routeId: '${type.name}_fixture',
              type: type,
              fromStopId: 'mexico',
              toStopId: 'megenagna',
            )!,
        ],
      );
      final repository = DriftRouteRepository(db);
      for (final entry in [
        ('anbessa_fixture', sampleFares[0]),
        ('minibus_fixture', sampleFares[6]),
      ]) {
        final fare = await repository.fareFor(
          routeId: entry.$1,
          fromStopId: 'mexico',
          toStopId: 'megenagna',
        );
        expect(fare?.amountEtb, entry.$2.amountEtb);
        expect(fare?.checkedOn.isAtSameMomentAs(entry.$2.checkedOn), isTrue);
        expect(
          await repository.fareFor(
            routeId: entry.$1,
            fromStopId: 'megenagna',
            toStopId: 'mexico',
          ),
          isNull,
        );
      }
    },
  );

  test('confirmed fares persist on reseeding without legacy matches', () async {
    final dataset = await GtfsDataset.load();
    expect(verifiedGtfsFares(dataset), isEmpty);
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await seedDatabase(db);
    await seedDatabase(db);
    expect(await db.select(db.fares).get(), hasLength(16));
    final repository = DriftRouteRepository(db);
    for (final corridor in dataset.routes) {
      final stops = corridor.stops.toList()
        ..sort((a, b) => a.sequence.compareTo(b.sequence));
      for (final type in domain.TransportType.values) {
        final fare = await repository.fareFor(
          routeId: '${type.name}_${corridor.id}',
          fromStopId: stops.first.id,
          toStopId: stops.last.id,
        );
        if (corridor.id == 'gtfs_15902171') {
          expect(fare, isNull); // Kazanchis is outside the confirmed pair.
          expect(
            await repository.fareFor(
              routeId: '${type.name}_${corridor.id}',
              fromStopId: stops[1].id,
              toStopId: stops.last.id,
            ),
            isNotNull,
          );
        } else {
          expect(fare, isNotNull);
        }
      }
    }
  });
}
