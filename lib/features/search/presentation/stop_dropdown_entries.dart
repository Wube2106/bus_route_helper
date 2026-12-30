import 'package:flutter/material.dart';

import '../../routes/data/passenger_stations.dart';
import '../../routes/domain/models.dart';

/// One entry per reviewed passenger station, with original stop IDs as values.
List<DropdownMenuEntry<String>> stopDropdownEntries(Iterable<Stop> stops) {
  final choices = <String, Stop>{};
  for (final stop in stops) {
    final id = passengerStationId(stop.id);
    if (!choices.containsKey(id) || stop.id == id) choices[id] = stop;
  }

  // Unknown same-name stops remain separate and are identified by their IDs
  // internally. Use their route context when it has been reviewed.
  return [
    for (final entry in choices.entries)
      DropdownMenuEntry(
        value: entry.key,
        label: passengerStationLabel(entry.value),
      ),
  ];
}
