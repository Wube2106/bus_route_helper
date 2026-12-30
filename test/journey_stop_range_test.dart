import 'package:bus_route_helper/features/routes/data/journey_stop_range.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('uses the first boarding and subsequent destination occurrence', () {
    final range = journeyStopRange(
      ['b', 'a', 'x', 'a', 'b', 'x', 'b'],
      boardStopId: 'a',
      alightStopId: 'b',
    );
    expect(range, (start: 1, end: 4));
  });

  test('rejects reverse, missing and identical endpoints', () {
    final stops = ['a', 'middle', 'b'];
    expect(
      journeyStopRange(stops, boardStopId: 'b', alightStopId: 'a'),
      isNull,
    );
    expect(
      journeyStopRange(stops, boardStopId: 'a', alightStopId: 'missing'),
      isNull,
    );
    expect(
      journeyStopRange(stops, boardStopId: 'missing', alightStopId: 'b'),
      isNull,
    );
    expect(
      journeyStopRange(stops, boardStopId: 'a', alightStopId: 'a'),
      isNull,
    );
  });
}
