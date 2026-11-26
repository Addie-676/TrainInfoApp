
import 'package:flutter_test/flutter_test.dart';
import 'package:railtrack_uk/main.dart';

void main() {
  group('Train Departure Time Tests', () {

    test('Formats a valid train departure time', () {
      final result = formatTime(
        '2026-11-04T16:05:00+00:00',
      );

      expect(result, '16:05');
    });

    test('Handles missing departure times', () {
      final result = formatTime(null);

      expect(result, 'TBC');
    });

    test('Handles invalid departure timestamps', () {
      final result = formatTime('invalid');

      expect(result, 'TBC');
    });

  });
}
