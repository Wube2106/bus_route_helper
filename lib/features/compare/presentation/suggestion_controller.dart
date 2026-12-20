import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../preferences/presentation/preferences_providers.dart';
import '../../routes/presentation/providers.dart';
import '../../search/presentation/search_providers.dart';
import '../domain/suggestion_service.dart';
import 'compare_providers.dart';
import 'suggestion_providers.dart';

class SuggestionController extends AsyncNotifier<Suggestion?> {
  @override
  Future<Suggestion?> build() async => null;

  Future<void> request() async {
    if (ref.read(aiConsentProvider) != true) {
      state = AsyncError(
        const SuggestionException(
          'AI suggestions require your consent. You can still compare routes without AI.',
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
      final repository = ref.read(routeRepositoryProvider);

      Future<String> stopName(String? stopId) async {
        if (stopId == null) return '';
        final stops = await repository.popularStops();
        return stops.firstWhere(
          (s) => s.id == stopId,
          orElse: () => stops.first,
        ).name;
      }

      final fromName = await stopName(query.fromId);
      final toName = await stopName(query.toId);
      final preference = ref.read(preferenceProvider);

      final options = await Future.wait(
        routes.map((r) async {
          final stops = await repository.stopsOfRoute(r.id);
          final fare = await repository.fareFor(
            routeId: r.id,
            fromStopId: query.fromId ?? '',
            toStopId: query.toId ?? '',
          );
          return RouteOption(
            routeId: r.id,
            name: r.name,
            type: r.type,
            stopCount: stops.length,
            fareEtb: fare?.amountEtb ?? 0,
          );
        }),
      );

      return ref.read(suggestionServiceProvider).suggest(
            fromName: fromName,
            toName: toName,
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
