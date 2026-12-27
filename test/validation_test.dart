import 'package:weather/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Forecast rejects incomplete series and invalid rain values', () {
    final day = {
      'time': ['2026-01-01'],
      'temperature_2m_min': [12],
      'temperature_2m_max': [18],
      'precipitation_probability_max': [null],
    };
    expect(checkedDays(day), day);
    for (final rain in [
      [],
      [110],
      ['sun'],
    ]) {
      expect(
        () => checkedDays({...day, 'precipitation_probability_max': rain}),
        throwsFormatException,
      );
    }
  });
}
