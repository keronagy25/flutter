import 'package:flutter/material.dart';
import '../../data/services/weather_api_service.dart';

class WeatherCard extends StatelessWidget {
  final WeatherModel weatherData;
  final bool isCompact;

  const WeatherCard({
    super.key,
    required this.weatherData,
    this.isCompact = false,
  });

  List<Color> get _gradientColors {
    final temp = weatherData.temperature;
    if (temp <= 0) {
      return [const Color(0xFF74B9FF), const Color(0xFF0984E3)];
    } else if (temp <= 15) {
      return [const Color(0xFF81ECEC), const Color(0xFF00CEC9)];
    } else if (temp <= 25) {
      return [const Color(0xFF55EFC4), const Color(0xFF00B894)];
    } else if (temp <= 35) {
      return [const Color(0xFFFDCB6E), const Color(0xFFE17055)];
    } else {
      return [const Color(0xFFFF7675), const Color(0xFFD63031)];
    }
  }

  IconData get _weatherIcon {
    final desc = weatherData.description.toLowerCase();
    if (desc.contains('clear') || desc.contains('sunny')) {
      return Icons.wb_sunny_rounded;
    } else if (desc.contains('cloud')) {
      return Icons.cloud_rounded;
    } else if (desc.contains('rain') || desc.contains('drizzle')) {
      return Icons.grain_rounded;
    } else if (desc.contains('snow')) {
      return Icons.ac_unit_rounded;
    } else if (desc.contains('thunder')) {
      return Icons.thunderstorm_rounded;
    } else {
      return Icons.wb_cloudy_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return isCompact ? _buildCompact() : _buildFull();
  }

  // ─── Full Card ────────────────────────
  Widget _buildFull() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: _gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _gradientColors.last.withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // City & Icon Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    weatherData.cityName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    weatherData.description.toUpperCase(),
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 11,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
              Icon(_weatherIcon, color: Colors.white, size: 50),
            ],
          ),

          const SizedBox(height: 16),

          // Temperature
          Text(
            '${weatherData.temperature.toStringAsFixed(0)}°C',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 48,
              fontWeight: FontWeight.w300,
            ),
          ),

          Text(
            'Feels like ${weatherData.feelsLike.toStringAsFixed(0)}°C',
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 16),

          Divider(color: Colors.white.withOpacity(0.3)),

          const SizedBox(height: 12),

          // Info Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _infoItem(
                Icons.water_drop_rounded,
                '${weatherData.humidity}%',
                'Humidity',
              ),
              _divider(),
              _infoItem(
                Icons.air_rounded,
                '${weatherData.windSpeed.toStringAsFixed(1)} m/s',
                'Wind',
              ),
              _divider(),
              _infoItem(
                Icons.thermostat_rounded,
                '${weatherData.feelsLike.toStringAsFixed(0)}°',
                'Feels',
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Compact Card ─────────────────────
  Widget _buildCompact() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: _gradientColors,
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _gradientColors.last.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(_weatherIcon, color: Colors.white, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  weatherData.cityName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  weatherData.description,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${weatherData.temperature.toStringAsFixed(0)}°C',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w300,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 18),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _divider() {
    return Container(
      height: 40,
      width: 1,
      color: Colors.white.withOpacity(0.3),
    );
  }
}