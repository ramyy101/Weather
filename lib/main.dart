import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

part 'forecast_service.dart';
part 'forecast_screen.dart';

void main() => runApp(
  MaterialApp(
    theme: ThemeData(colorSchemeSeed: Colors.indigo),
    home: const Forecast(),
  ),
);
