import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

void main() => runApp(
  MaterialApp(
    theme: ThemeData(colorSchemeSeed: Colors.indigo),
    home: const Forecast(),
  ),
);

class Forecast extends StatefulWidget {
  final Dio? client;
  const Forecast({super.key, this.client});
  @override
  State<Forecast> createState() => _Forecast();
}

class _Forecast extends State<Forecast> {
  final city = TextEditingController(text: 'Cairo');
  late final api =
      widget.client ??
      Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 15),
        ),
      );
  String place = '', error = '';
  Map daily = {};
  bool busy = false;
  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    city.dispose();
    api.close(force: true);
    super.dispose();
  }

  Future<void> load() async {
    if (busy || city.text.trim().isEmpty) return;
    setState(() {
      busy = true;
      error = '';
      daily = {};
      place = '';
    });
    try {
      final results =
          (await api.get(
                'https://geocoding-api.open-meteo.com/v1/search',
                queryParameters: {'name': city.text.trim(), 'count': 1},
              )).data['results']
              as List?;
      if (results == null || results.isEmpty) throw const FormatException();
      final p = results.first;
      final data = (await api.get(
        'https://api.open-meteo.com/v1/forecast',
        queryParameters: {
          'latitude': p['latitude'],
          'longitude': p['longitude'],
          'timezone': 'auto',
          'daily':
              'temperature_2m_max,temperature_2m_min,precipitation_probability_max',
        },
      )).data;
      daily = data['daily'];
      place = "${p['name']}, ${p['country']}";
    } on FormatException {
      error = 'City not found.';
    } catch (_) {
      error = 'Forecast unavailable. Please retry.';
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Weekly forecast')),
    body: ListView(
      padding: const EdgeInsets.all(18),
      children: [
        TextField(
          controller: city,
          onSubmitted: (_) => load(),
          decoration: InputDecoration(
            labelText: 'City',
            border: const OutlineInputBorder(),
            suffixIcon: IconButton(
              onPressed: load,
              icon: const Icon(Icons.search),
            ),
          ),
        ),
        if (busy) const LinearProgressIndicator(),
        Text(error),
        Text(place, style: Theme.of(context).textTheme.headlineMedium),
        for (int i = 0; i < (daily['time'] as List? ?? []).length; i++)
          Card(
            child: ListTile(
              title: Text(daily['time'][i]),
              subtitle: Text(
                "Rain ${daily['precipitation_probability_max'][i] ?? '–'}%",
              ),
              trailing: Text(
                "${daily['temperature_2m_min'][i]}° / ${daily['temperature_2m_max'][i]}°C",
              ),
            ),
          ),
        const Text(
          'Weather data by Open-Meteo · open-meteo.com\nLocation data by GeoNames',
        ),
      ],
    ),
  );
}
