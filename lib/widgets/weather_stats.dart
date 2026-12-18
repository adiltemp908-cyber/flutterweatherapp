import 'package:flutter/material.dart';
import 'package:flutter_responsive_login_ui/models/weather_models.dart';
import 'package:flutter_responsive_login_ui/pallete.dart';
import 'package:flutter_responsive_login_ui/utils/weather_style.dart';
import 'package:flutter_responsive_login_ui/widgets/glass_card.dart';

class WeatherStats extends StatelessWidget {
  final WeatherData data;
  const WeatherStats({super.key, required this.data});

  String _windLabel(double kmh) {
    if (kmh < 5) return 'Calm';
    if (kmh < 20) return 'Light breeze';
    if (kmh < 40) return 'Moderate';
    if (kmh < 60) return 'Strong';
    return 'Very strong';
  }

  String _humidityLabel(int h) {
    if (h < 30) return 'Dry';
    if (h < 60) return 'Comfortable';
    if (h < 80) return 'Humid';
    return 'Very humid';
  }

  String _uvLabel(double uv) {
    if (uv < 3) return 'Low';
    if (uv < 6) return 'Moderate';
    if (uv < 8) return 'High';
    if (uv < 11) return 'Very high';
    return 'Extreme';
  }

  String _pressureLabel(double hpa) {
    if (hpa < 1009) return 'Low';
    if (hpa < 1023) return 'Normal';
    return 'High';
  }

  @override
  Widget build(BuildContext context) {
    final c = data.current;

    return GlassCard(
      title: 'Details',
      icon: Icons.tune,
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _StatTile(
                icon: Icons.air,
                label: 'Wind',
                value: '${c.windSpeed.round()} km/h',
                sub: _windLabel(c.windSpeed),
              ),
              _StatTile(
                icon: Icons.water_drop_outlined,
                label: 'Humidity',
                value: '${c.humidity}%',
                sub: _humidityLabel(c.humidity),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _StatTile(
                icon: Icons.wb_sunny_outlined,
                label: 'UV index',
                value: data.uvIndex.round().toString(),
                sub: _uvLabel(data.uvIndex),
              ),
              _StatTile(
                icon: Icons.speed,
                label: 'Pressure',
                value: '${c.pressure.round()} hPa',
                sub: _pressureLabel(c.pressure),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _StatTile(
                icon: Icons.wb_twilight,
                label: 'Sunrise',
                value: formatTime(data.sunrise),
              ),
              _StatTile(
                icon: Icons.nights_stay_outlined,
                label: 'Sunset',
                value: formatTime(data.sunset),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String? sub;

  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    this.sub,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: Pallete.hintColor),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(fontSize: 13, color: Pallete.hintColor),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          if (sub != null)
            Text(
              sub!,
              style: const TextStyle(fontSize: 13, color: Pallete.hintColor),
            ),
        ],
      ),
    );
  }
}
