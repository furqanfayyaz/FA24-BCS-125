import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {
  static const String apiKey = 'YOUR_OPENWEATHERMAP_API_KEY'; // Replace with user's key or use mock

  Future<WeatherModel> fetchWeather(String cityName) async {
    final url = Uri.parse(
      'https://api.openweathermap.org/data/2.5/weather?q=$cityName&appid=$apiKey&units=metric',
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return WeatherModel.fromJson(data);
      } else {
        // If API key is placeholder or invalid, fallback to mock data for demo / testing
        return _getMockWeather(cityName);
      }
    } catch (e) {
      if (kDebugMode) print('Network error: $e');
      return _getMockWeather(cityName);
    }
  }

  WeatherModel _getMockWeather(String cityName) {
    final name = cityName.isEmpty ? 'Islamabad' : cityName;
    return WeatherModel(
      cityName: name[0].toUpperCase() + name.substring(1),
      temperature: 28.5,
      condition: 'Clear',
      description: 'scattered clouds',
      humidity: 55,
      windSpeed: 4.2,
      iconCode: '01d',
    );
  }
}
