import 'package:flutter/material.dart';
import 'package:flutter_responsive_login_ui/models/weather_models.dart';
import 'package:flutter_responsive_login_ui/pallete.dart';
import 'package:flutter_responsive_login_ui/utils/weather_style.dart';


class WeatherHero extends StatelessWidget {
  final WeatherData data;
  const WeatherHero({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final current = data.current;
    final today = data.daily.first;
    final style = weatherStyle(current.weatherCode, isDay: current.isDay);

    return Column(
      children: [
        Text(
          '${formatDate(current.time)} · ${formatTime(current.time)} local time',
          style: const TextStyle(fontSize: 14, color: Pallete.hintColor),
        ),
        const SizedBox(height: 16),
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) =>
              Pallete.brandGradient.createShader(bounds),
          child: Icon(style.icon, size: 84, color: Colors.white),
        ),
        Text(
          formatTemp(current.temperature),
          style: const TextStyle(
            fontSize: 104,
            height: 1.05,
            fontWeight: FontWeight.w300,
            letterSpacing: -4,
          ),
        ),
        Text(
          style.label,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Text(
          'Feels like ${formatTemp(current.feelsLike)}   •   '
          'H ${formatTemp(today.max)}  L ${formatTemp(today.min)}',
          style: const TextStyle(fontSize: 15, color: Pallete.hintColor),
        ),
      ],
    );
  }
}
