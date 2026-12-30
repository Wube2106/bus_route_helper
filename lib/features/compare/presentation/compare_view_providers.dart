import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routes/domain/models.dart';
import '../../routes/presentation/providers.dart';
import '../../search/presentation/search_providers.dart';
import 'compare_providers.dart';

typedef CompareEntry = ({BusRoute route, int stopCount, Fare? fare});

final compareEntriesProvider = FutureProvider<List<CompareEntry>>((ref) async {
  final repository = ref.watch(routeRepositoryProvider);
  final routesFuture = ref.watch(comparedRoutesProvider.future);

  final routes = await routesFuture;
  final entries = <CompareEntry>[];

  for (final route in routes) {
    final resolved = await ref.watch(
      resolvedRouteJourneyProvider(route.id).future,
    );
    final stops = resolved == null
        ? await repository.stopsOfRoute(route.id)
        : await repository.stopsForJourney(
            routeId: route.id,
            boardStopId: resolved.fromId,
            alightStopId: resolved.toId,
          );

    final fare = resolved == null
        ? null
        : await repository.fareFor(
            routeId: route.id,
            fromStopId: resolved.fromId,
            toStopId: resolved.toId,
          );

    entries.add((route: route, stopCount: stops.length, fare: fare));
  }

  return entries;
});

final compareJourneyNamesProvider = FutureProvider<({String from, String to})>((
  ref,
) async {
  final query = ref.watch(journeyQueryProvider);
  final repository = ref.watch(routeRepositoryProvider);

  final from = query.fromId == null
      ? null
      : await repository.stopById(query.fromId!);
  final to = query.toId == null ? null : await repository.stopById(query.toId!);

  return (from: from?.name ?? '?', to: to?.name ?? '?');
});
