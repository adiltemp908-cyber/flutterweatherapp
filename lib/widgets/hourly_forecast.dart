import 'package:flutter/material.dart';
import 'package:flutter_responsive_login_ui/models/weather_models.dart';
import 'package:flutter_responsive_login_ui/pallete.dart';
import 'package:flutter_responsive_login_ui/utils/weather_style.dart';
import 'package:flutter_responsive_login_ui/widgets/glass_card.dart';

class HourlyForecastCard extends StatelessWidget {
  final List<HourlyForecast> hours;
  const HourlyForecastCard({super.key, required this.hours});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      title: '24-hour forecast',
      icon: Icons.schedule,
      child: SizedBox(
        height: 116,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: hours.length,
          separatorBuilder: (_, __) => const SizedBox(width: 18),
          itemBuilder: (context, index) =>
              _HourItem(hour: hours[index], isNow: index == 0),
        ),
      ),
    );
  }
}

class _HourItem extends StatelessWidget {
  final HourlyForecast hour;
  final bool isNow;
  const _HourItem({required this.hour, required this.isNow});

  @override
  Widget build(BuildContext context) {
    final style = weatherStyle(hour.weatherCode, isDay: hour.isDay);

    return SizedBox(
      width: 48,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            isNow ? 'Now' : formatHour(hour.time),
            style: TextStyle(
              fontSize: 13,
              fontWeight: isNow ? FontWeight.w700 : FontWeight.w500,
              color: isNow ? Colors.white : Pallete.hintColor,
            ),
          ),
          Icon(style.icon, size: 26),
          
          SizedBox(
            height: 14,
            child: hour.rainChance >= 20
                ? Text(
                    '${hour.rainChance}%',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Pallete.rainColor,
                    ),
                  )
                : null,
          ),
          Text(
            formatTemp(hour.temperature),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
