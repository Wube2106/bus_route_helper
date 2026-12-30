import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routes/domain/models.dart';
import '../../routes/data/passenger_stations.dart';
import '../../routes/presentation/providers.dart';
import '../../preferences/domain/last_search.dart';
import '../../preferences/presentation/preferences_providers.dart';

/// What the user chose on the Home screen (stop ids, null = not chosen yet).
typedef JourneyQuery = ({String? fromId, String? toId});

class JourneyQueryNotifier extends Notifier<JourneyQuery> {
  @override
  JourneyQuery build() {
    // Bootstrap initializes the journey once. Later preference updates must
    // not replace selections made during the current session.
    final lastSearch = ref.read(preferencesBootstrapProvider).lastSearch;

    return (fromId: lastSearch?.fromStopId, toId: lastSearch?.toStopId);
  }

  void setFrom(String? id) {
    state = (fromId: id, toId: state.toId);
    _persistIfComplete();
  }

  void setTo(String? id) {
    state = (fromId: state.fromId, toId: id);
    _persistIfComplete();
  }

  void setJourney({required String fromId, required String toId}) {
    state = (fromId: fromId, toId: toId);
    _persistIfComplete();
  }

  void _persistIfComplete() {
    final current = state;

    if (current.fromId == null || current.toId == null) return;

    unawaited(
      ref
          .read(preferencesRepositoryProvider)
          .writeLastSearch(
            LastSearch(fromStopId: current.fromId!, toStopId: current.toId!),
          ),
    );
  }
}

final journeyQueryProvider =
    NotifierProvider<JourneyQueryNotifier, JourneyQuery>(
      JourneyQueryNotifier.new,
    );

/// Routes that go from the chosen start to the chosen destination,
/// narrowed by the type filter (All / Minibus / Anbessa).
final journeyResultsProvider = FutureProvider<List<BusRoute>>((ref) async {
  final query = ref.watch(journeyQueryProvider);
  final filter = ref.watch(typeFilterProvider);
  if (query.fromId == null || query.toId == null) return [];

  final routes = await findPassengerRoutes(
    ref.watch(routeRepositoryProvider),
    fromId: query.fromId!,
    toId: query.toId!,
  );
  if (filter == null) return routes;
  return routes.where((r) => r.type == filter).toList();
});

/// The actual stop IDs used by this route for the current passenger selection.
final resolvedRouteJourneyProvider =
    FutureProvider.family<RouteJourneyStops?, String>((ref, routeId) {
      final query = ref.watch(journeyQueryProvider);
      if (query.fromId == null || query.toId == null) return null;
      return resolveRouteJourney(
        ref.watch(routeRepositoryProvider),
        routeId: routeId,
        fromId: query.fromId!,
        toId: query.toId!,
      );
    });

/// The fare of one route for the current journey (null if unknown).
final routeFareProvider = FutureProvider.family<Fare?, String>((
  ref,
  routeId,
) async {
  final stops = await ref.watch(resolvedRouteJourneyProvider(routeId).future);
  if (stops == null) return null;
  return ref
      .watch(routeRepositoryProvider)
      .fareFor(
        routeId: routeId,
        fromStopId: stops.fromId,
        toStopId: stops.toId,
      );
});

// Shared stop and route lookups used by the application screens.
final allStopsProvider = FutureProvider<List<Stop>>(
  (ref) => ref.watch(routeRepositoryProvider).searchStops(''),
);

final stopByIdProvider = FutureProvider.family<Stop?, String>(
  (ref, id) => ref.watch(routeRepositoryProvider).stopById(id),
);

final routeByIdProvider = FutureProvider.family<BusRoute?, String>(
  (ref, id) => ref.watch(routeRepositoryProvider).routeById(id),
);

final stopsOfRouteProvider = FutureProvider.family<List<Stop>, String>(
  (ref, routeId) => ref.watch(routeRepositoryProvider).stopsOfRoute(routeId),
);
