import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather/main.dart';

void main() {
  testWidgets('search, display a day, then clear stale data for unknown city', (
    t,
  ) async {
    final api = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) {
            h.resolve(
              Response(
                requestOptions: o,
                statusCode: 200,
                data: o.path.contains('geocoding')
                    ? {
                        'results': o.queryParameters['name'] == 'Cairo'
                            ? [
                                {
                                  'name': 'Cairo',
                                  'country': 'Egypt',
                                  'latitude': 30,
                                  'longitude': 31,
                                },
                              ]
                            : [],
                      }
                    : {
                        'daily': {
                          'time': ['2026-12-25'],
                          'temperature_2m_min': [14],
                          'temperature_2m_max': [23],
                          'precipitation_probability_max': [10],
                        },
                      },
              ),
            );
          },
        ),
      );
    await t.pumpWidget(MaterialApp(home: Forecast(client: api)));
    await t.pumpAndSettle();
    expect(find.text('Cairo, Egypt'), findsOneWidget);
    expect(find.text('2026-12-25'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'Missing');
    await t.tap(find.byIcon(Icons.search));
    await t.pumpAndSettle();
    expect(find.text('City not found.'), findsOneWidget);
    expect(find.text('2026-12-25'), findsNothing);
  });
}
