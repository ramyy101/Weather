part of 'main.dart';

class CityMissing implements Exception {
  const CityMissing();
}

class ForecastService {
  final Dio api;
  ForecastService(this.api);
  Future<({String place, Map daily})> fetch(String city) async {
    final results =
        (await api.get(
              'https://geocoding-api.open-meteo.com/v1/search',
              queryParameters: {'name': city, 'count': 1},
            )).data['results']
            as List?;
    if (results == null || results.isEmpty) throw const CityMissing();
    final p = results.first;
    final data = (await api.get(
      'https://api.open-meteo.com/v1/forecast',
      queryParameters: {
        'latitude': p['latitude'],
        'longitude': p['longitude'],
        'timezone': 'auto',
        'daily': 'temperature_2m_max,temperature_2m_min,precipitation_probability_max',
      },
    )).data;

    return (
      place: "${p['name']}, ${p['country'] ?? ''}".trim(),
      daily: checkedDays(data['daily']),
    );
  }
}

Map checkedDays(Object? data) {
  if (data is! Map || data['time'] is! List) throw const FormatException();
  final dates = data['time'] as List;
  if (dates.isEmpty ||
      dates.any((d) => d is! String || DateTime.tryParse(d) == null))
    throw const FormatException();
  for (final key in [
    'temperature_2m_min',
    'temperature_2m_max',
    'precipitation_probability_max',
  ]) {
    final values = data[key];
    if (values is! List ||
        values.length != dates.length ||
        values.any(
          (v) =>
              !(key == 'precipitation_probability_max' && v == null) &&
              (v is! num ||
                  !v.isFinite ||
                  (key == 'precipitation_probability_max' &&
                      (v < 0 || v > 100))),
        ))
      throw const FormatException();
  }
  return data;
}
