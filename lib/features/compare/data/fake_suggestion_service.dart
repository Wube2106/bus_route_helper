import '../domain/suggestion_service.dart';

class FakeSuggestionService implements SuggestionService {
  @override
  Future<Suggestion> suggest({
    required String fromName,
    required String toName,
    required Preference preference,
    required List<RouteOption> options,
    String? fromStopId,
    String? toStopId,
  }) async {
    if (options.isEmpty) {
      throw const SuggestionException('Pick routes to compare first.');
    }

    switch (preference) {
      case Preference.cheapest:
        return _cheapest(options);
      case Preference.fewestStops:
        return _fewestStops(options);
      case Preference.none:
        final first = options.first;
        return Suggestion(
          routeId: first.routeId,
          reason:
              '${first.name} is one of the available options from '
              '$fromName to $toName. No particular preference was applied.',
        );
    }
  }

  double? _fare(RouteOption option) => option.fare?.amountEtb;

  String _etb(double value) =>
      value == value.roundToDouble() ? value.toStringAsFixed(0) : '$value';

  Suggestion _cheapest(List<RouteOption> options) {
    final knownFares = options
        .where((option) => _fare(option) != null)
        .toList();

    if (knownFares.isEmpty) {
      throw const SuggestionException(
        'A fare-based suggestion is unavailable because none of the '
        'compared routes has a recorded fare.',
      );
    }

    knownFares.sort((a, b) {
      final byFare = _fare(a)!.compareTo(_fare(b)!);
      return byFare != 0 ? byFare : a.stopCount.compareTo(b.stopCount);
    });

    final best = knownFares.first;
    final second = knownFares.length > 1 ? knownFares[1] : null;
    final hasUnknownFares = knownFares.length < options.length;
    final amount = _etb(_fare(best)!);

    final qualification = hasUnknownFares
        ? ' Other compared routes have no recorded fare, so this may not '
              'be the cheapest overall.'
        : '';

    if (second == null || _fare(best)! < _fare(second)!) {
      return Suggestion(
        routeId: best.routeId,
        reason:
            '${best.name} has the lowest recorded fare '
            '(ETB $amount).$qualification',
      );
    }

    if (_fare(best) == _fare(second) && best.stopCount < second.stopCount) {
      return Suggestion(
        routeId: best.routeId,
        reason:
            'The recorded fares are equal (ETB $amount), but ${best.name} has fewer stops '
            '(${best.stopCount}).$qualification',
      );
    }

    return Suggestion(
      routeId: best.routeId,
      reason:
          'The compared routes with recorded fares have the same fare '
          'and stop count. ${best.name} is one of the tied options; '
          'the recorded fares are equal.$qualification',
    );
  }

  Suggestion _fewestStops(List<RouteOption> options) {
    final sorted = [...options]
      ..sort((a, b) {
        final byStops = a.stopCount.compareTo(b.stopCount);
        if (byStops != 0) return byStops;

        final aFare = _fare(a);
        final bFare = _fare(b);
        if (aFare == null && bFare != null) return 1;
        if (aFare != null && bFare == null) return -1;
        if (aFare == null || bFare == null) return 0;

        return aFare.compareTo(bFare);
      });

    final best = sorted.first;
    final second = sorted.length > 1 ? sorted[1] : null;

    if (second == null || best.stopCount < second.stopCount) {
      return Suggestion(
        routeId: best.routeId,
        reason: '${best.name} has the fewest stops (${best.stopCount}).',
      );
    }

    final bestFare = _fare(best);
    final secondFare = _fare(second);

    if (bestFare != null && secondFare != null && bestFare < secondFare) {
      return Suggestion(
        routeId: best.routeId,
        reason:
            'The options have the same number of stops '
            '(${best.stopCount}). ${best.name} has the lower recorded '
            'fare (ETB ${_etb(bestFare)}).',
      );
    }

    if (bestFare != null && secondFare == null) {
      return Suggestion(
        routeId: best.routeId,
        reason:
            'The options have the same number of stops '
            '(${best.stopCount}). ${best.name} has a recorded fare '
            '(ETB ${_etb(bestFare)}); the other fare is unknown.',
      );
    }

    return Suggestion(
      routeId: best.routeId,
      reason:
          'The options have the same number of stops. ${best.name} is '
          'one of the options with the fewest stops.',
    );
  }
}
