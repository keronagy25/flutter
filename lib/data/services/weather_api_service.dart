import 'package:dio/dio.dart';

class WeatherApiService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.openweathermap.org/data/2.5',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  static const String _apiKey = 'bd5e378503939ddaee76f12ad7a97608';

  // ─── Get Weather ──────────────────────
  Future<WeatherModel?> getWeather(String city) async {
    try {
      final response = await _dio.get(
        '/weather',
        queryParameters: {
          'q': city,
          'appid': _apiKey,
          'units': 'metric',
        },
      );
      if (response.statusCode == 200) {
        return WeatherModel.fromJson(response.data);
      }
      return null;
    } on DioException catch (_) {
      return _mockWeather(city);
    }
  }

  // ─── Mock fallback ────────────────────
  WeatherModel _mockWeather(String city) {
    return WeatherModel(
      cityName: city,
      temperature: 22.0,
      feelsLike: 20.0,
      description: 'partly cloudy',
      humidity: 65,
      windSpeed: 3.5,
      icon: '02d',
    );
  }
}

// ─── Weather Model ────────────────────
class WeatherModel {
  final String cityName;
  final double temperature;
  final double feelsLike;
  final String description;
  final int humidity;
  final double windSpeed;
  final String icon;

  WeatherModel({
    required this.cityName,
    required this.temperature,
    required this.feelsLike,
    required this.description,
    required this.humidity,
    required this.windSpeed,
    required this.icon,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      cityName: json['name'] ?? '',
      temperature: (json['main']['temp'] ?? 0).toDouble(),
      feelsLike: (json['main']['feels_like'] ?? 0).toDouble(),
      description: json['weather'][0]['description'] ?? '',
      humidity: json['main']['humidity'] ?? 0,
      windSpeed: (json['wind']['speed'] ?? 0).toDouble(),
      icon: json['weather'][0]['icon'] ?? '01d',
    );
  }

  String get iconUrl =>
      'https://openweathermap.org/img/wn/$icon@2x.png';
}