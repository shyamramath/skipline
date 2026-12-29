import 'package:aneighbour/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final today = DateTime(2027, 1, 5);

  test('only offers arrival windows that have not started', () {
    expect(openTimeSlots(today, DateTime(2027, 1, 5, 8, 59)), timeSlots);
    expect(openTimeSlots(today, DateTime(2027, 1, 5, 9)), timeSlots.sublist(1));
    expect(openTimeSlots(today, DateTime(2027, 1, 5, 15, 57)), [
      '6:00 PM – 8:00 PM',
    ]);
    expect(openTimeSlots(today, DateTime(2027, 1, 5, 18)), isEmpty);
  });

  test('offers every window on a later day', () {
    expect(
      openTimeSlots(DateTime(2027, 1, 6), DateTime(2027, 1, 5, 23)),
      timeSlots,
    );
  });
}
