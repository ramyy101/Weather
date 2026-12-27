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
  Widget build(BuildContext context) {
    final dates = daily['time'] as List? ?? [];
    final rain = daily['precipitation_probability_max'];
    final wet = dates.isNotEmpty && (rain.first ?? 0) >= 50;
    final ink = Color(0xff122c4a);
    return Scaffold(
      backgroundColor: Color(0xfff2f6fc),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(20, 28, 20, 24),
          children: [
            Row(
              children: [
                Icon(Icons.cloud_outlined, color: ink, size: 28),
                SizedBox(width: 10),
                Text(
                  'Weekly forecast',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: ink,
                  ),
                ),
              ],
            ),
            SizedBox(height: 22),
            TextField(
              controller: city,
              onSubmitted: (_) => load(),
              decoration: InputDecoration(
                hintText: 'City',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
                suffixIcon: IconButton(
                  onPressed: load,
                  icon: Icon(Icons.search),
                ),
              ),
            ),
            SizedBox(height: 20),
            if (busy) const LinearProgressIndicator(),
            if (error.isNotEmpty) Text(error),
            if (dates.isNotEmpty) ...[
              Container(
                padding: EdgeInsets.all(24),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(26),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: wet
                        ? [Color(0xff253657), Color(0xff557b95)]
                        : [Color(0xff114dba), Color(0xff598cf5)],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      place,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "${daily['temperature_2m_max'][0]}°",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 70,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Icon(
                          wet
                              ? Icons.water_drop_rounded
                              : Icons.thermostat_rounded,
                          size: 76,
                          color: wet
                              ? Colors.lightBlueAccent
                              : Color(0xffffdb78),
                        ),
                      ],
                    ),
                    Text(
                      "Daily high  ·  Low ${daily['temperature_2m_min'][0]}°C  ·  Rain ${rain[0] ?? '–'}%",
                      style: TextStyle(color: Colors.white, fontSize: 15),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20),
              for (int i = 0; i < dates.length; i++)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          dates[i],
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: ink,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.water_drop_outlined,
                        color: Colors.blue,
                        size: 17,
                      ),
                      SizedBox(width: 3),
                      SizedBox(width: 56, child: Text("${rain[i] ?? '–'}%")),
                      Text(
                        "${daily['temperature_2m_min'][i]}° / ${daily['temperature_2m_max'][i]}°C",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: ink,
                        ),
                      ),
                    ],
                  ),
                ),
              SizedBox(height: 20),
              Text(
                'Weather data by Open-Meteo · open-meteo.com\nLocation data by GeoNames',
                style: TextStyle(color: Colors.blueGrey, fontSize: 13),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
