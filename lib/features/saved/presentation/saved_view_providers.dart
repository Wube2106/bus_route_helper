import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routes/domain/models.dart';
import '../../routes/presentation/providers.dart';
import '../domain/saved_route.dart';
import 'saved_providers.dart';

typedef SavedEntry = ({
  SavedRoute saved,
  String routeName,
  String typeLabel,
  String fromName,
  String toName,
  Fare? fare,
  bool isAvailable,
});

final savedEntriesProvider = FutureProvider<List<SavedEntry>>((ref) async {
  final saved = await ref.watch(savedRoutesProvider.future);
  final repository = ref.watch(routeRepositoryProvider);
  final entries = <SavedEntry>[];

  for (final item in saved) {
    final route = await repository.routeById(item.routeId);
    final from = await repository.stopById(item.boardStopId);
    final to = await repository.stopById(item.alightStopId);

    final isAvailable = route != null && from != null && to != null;
    final fare = isAvailable
        ? await repository.fareFor(
            routeId: item.routeId,
            fromStopId: item.boardStopId,
            toStopId: item.alightStopId,
          )
        : null;

    entries.add((
      saved: item,
      routeName: route?.name ?? 'Unavailable saved route',
      typeLabel: route == null
          ? 'Unavailable'
          : route.type == TransportType.anbessa
          ? 'Anbessa'
          : 'Minibus',
      fromName: from?.name ?? 'Unknown stop',
      toName: to?.name ?? 'Unknown stop',
      fare: fare,
      isAvailable: isAvailable,
    ));
  }

  return entries;
});
