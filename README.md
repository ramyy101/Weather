# Weather

Flutter mobile client for Open-Meteo. Search for a city to see daily minimum and maximum temperatures in °C and the probability of rain in local time. The first geocoding match is displayed with its country.

Run `flutter pub get`, `flutter test`, then `flutter run` on Android or iOS with Dart 3.12.2 or newer. The widget test supplies local HTTP responses to verify results and empty searches. Live forecasts require internet access.

Data from [Open-Meteo](https://open-meteo.com/) and [GeoNames](https://www.geonames.org/). The city query and selected coordinates are sent to Open-Meteo.
