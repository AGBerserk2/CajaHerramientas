import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const double santoDomingoLat = 18.4861;
const double santoDomingoLong = -69.9312;

class WeatherResult {
  final double temperature;
  final double windSpeed;
  final int weatherCode;
  final DateTime time;

  WeatherResult({
    required this.temperature,
    required this.windSpeed,
    required this.weatherCode,
    required this.time,
  });

  factory WeatherResult.fromJson(Map<String, dynamic> json) {
    final current = json['current_weather'] as Map<String, dynamic>;
    return WeatherResult(
      temperature: (current['temperature'] as num).toDouble(),
      windSpeed: (current['windspeed'] as num).toDouble(),
      weatherCode: current['weathercode'] as int,
      time: DateTime.parse(current['time'] as String),
    );
  }
}

class WeatherDescription {
  final String text;
  final IconData icon;

  const WeatherDescription(this.text, this.icon);
}

WeatherDescription describeWeatherCode(int code) {
  if (code == 0) return const WeatherDescription('Cielo despejado', Icons.wb_sunny);
  if (code == 1 || code == 2) {
    return const WeatherDescription('Parcialmente nublado', Icons.wb_cloudy);
  }
  if (code == 3) return const WeatherDescription('Nublado', Icons.cloud);
  if (code == 45 || code == 48) return const WeatherDescription('Neblina', Icons.foggy);
  if (code >= 51 && code <= 57) {
    return const WeatherDescription('Llovizna', Icons.grain);
  }
  if (code >= 61 && code <= 67) {
    return const WeatherDescription('Lluvia', Icons.water_drop);
  }
  if (code >= 71 && code <= 77) {
    return const WeatherDescription('Nieve', Icons.ac_unit);
  }
  if (code >= 80 && code <= 82) {
    return const WeatherDescription('Chubascos', Icons.umbrella);
  }
  if (code >= 95) {
    return const WeatherDescription('Tormenta eléctrica', Icons.thunderstorm);
  }
  return const WeatherDescription('Condición desconocida', Icons.help_outline);
}

class WeatherService {
  Future<WeatherResult> getSantoDomingoWeather() async {
    final uri = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=$santoDomingoLat'
      '&longitude=$santoDomingoLong'
      '&current_weather=true'
      '&timezone=America%2FSanto_Domingo',
    );
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Error al consultar el clima (${response.statusCode})');
    }

    return WeatherResult.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }
}
