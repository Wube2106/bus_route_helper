import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../preferences/presentation/preferences_providers.dart';
import '../../routes/presentation/providers.dart';
import '../../search/presentation/search_providers.dart';
import '../domain/suggestion_service.dart';
import 'compare_providers.dart';
import 'suggestion_providers.dart';

class SuggestionController extends AsyncNotifier<Suggestion?> {
  @override
  Future<Suggestion?> build() async {
    ref.watch(journeyQueryProvider);
    ref.watch(compareSelectionProvider);
    ref.watch(preferenceProvider);
    return null;
  }

  Future<void> request() async {
    if (ref.read(aiConsentProvider) != true) {
      state = AsyncError(
        const SuggestionException(
          'Route suggestions require your consent. You can still compare routes without a suggestion.',
        ),
        StackTrace.current,
      );
      return;
    }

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
          final stops = await repository.stopsForJourney(
            routeId: route.id,
            boardStopId: query.fromId!,
            alightStopId: query.toId!,
          );
          final fare = await repository.fareFor(
            routeId: route.id,
            fromStopId: query.fromId!,
            toStopId: query.toId!,
          );

          return RouteOption(
            routeId: route.id,
            name: route.name,
            type: route.type,
            stopCount: stops.length,
            fareEtb: fare?.amountEtb,
          );
        }),
      );

      return ref
          .read(suggestionServiceProvider)
          .suggest(
            fromName: fromStop.name,
            toName: toStop.name,
            preference: preference,
            options: options,
          );
    });
  }
}

final suggestionControllerProvider =
    AsyncNotifierProvider<SuggestionController, Suggestion?>(
      SuggestionController.new,
    );
