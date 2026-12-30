import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routes/presentation/providers.dart';
import '../../routes/domain/models.dart';
import '../../search/presentation/search_providers.dart';
import '../domain/suggestion_service.dart';
import 'compare_providers.dart';
import 'ai_consent_provider.dart';
import 'suggestion_providers.dart';

class SuggestionController extends AsyncNotifier<Suggestion?> {
  @override
  Future<Suggestion?> build() async {
    ref.watch(journeyQueryProvider);
    ref.watch(compareSelectionProvider);
    ref.watch(preferenceProvider);
    return null;
  }

  Future<void> request({bool hosted = false}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final routes = await ref.read(comparedRoutesProvider.future);
      if (routes.length < 2) {
        throw const SuggestionException('Select two routes to compare.');
      }

      final query = ref.read(journeyQueryProvider);
      if (query.fromId == null || query.toId == null) {
        throw const SuggestionException(
          'Select a starting point and destination before requesting a suggestion.',
        );
      }

      final repository = ref.read(routeRepositoryProvider);

      final fromStop = await repository.stopById(query.fromId!);
      final toStop = await repository.stopById(query.toId!);

      if (fromStop == null || toStop == null) {
        throw const SuggestionException(
          'The selected journey stops could not be found. Please select your journey again.',
        );
      }

      final preference = ref.read(preferenceProvider);

      final options = await Future.wait(
        routes.map((route) async {
          final resolved = await ref.read(
            resolvedRouteJourneyProvider(route.id).future,
          );
          final stops = resolved == null
              ? <Stop>[]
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

          return RouteOption(
            routeId: route.id,
            name: route.name,
            type: route.type,
            stopCount: stops.length,
            fare: fare,
          );
        }),
      );

      final consent = hosted && await ref.read(aiConsentProvider.future);
      final service = ref.read(
        consent ? hostedSuggestionServiceProvider : suggestionServiceProvider,
      );
      return service.suggest(
        fromName: fromStop.name,
        toName: toStop.name,
        preference: preference,
        options: options,
        fromStopId: query.fromId,
        toStopId: query.toId,
      );
    });
  }
}

final suggestionControllerProvider =
    AsyncNotifierProvider<SuggestionController, Suggestion?>(
      SuggestionController.new,
    );
