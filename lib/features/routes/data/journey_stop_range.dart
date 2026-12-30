/// Returns the inclusive range from the first boarding stop to the first
/// subsequent destination in an already ordered route sequence.
({int start, int end})? journeyStopRange(
  List<String> stopIds, {
  required String boardStopId,
  required String alightStopId,
}) {
  if (boardStopId == alightStopId) return null;
  int? start;
  for (var index = 0; index < stopIds.length; index++) {
    final id = stopIds[index];
    if (start == null && id == boardStopId) {
      start = index;
    } else if (start != null && id == alightStopId) {
      return (start: start, end: index);
    }
  }
  return null;
}
