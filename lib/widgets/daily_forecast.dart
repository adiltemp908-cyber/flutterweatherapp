import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_responsive_login_ui/models/weather_models.dart';
import 'package:flutter_responsive_login_ui/pallete.dart';
import 'package:flutter_responsive_login_ui/utils/weather_style.dart';
import 'package:flutter_responsive_login_ui/widgets/glass_card.dart';

class DailyForecastCard extends StatelessWidget {
  final List<DailyForecast> days;
  const DailyForecastCard({super.key, required this.days});

  @override
  Widget build(BuildContext context) {
    
    final weekMin = days.map((d) => d.min).reduce(math.min);
    final weekMax = days.map((d) => d.max).reduce(math.max);

    return GlassCard(
      title: '7-day forecast',
      icon: Icons.calendar_month,
      child: Column(
        children: [
          for (var i = 0; i < days.length; i++)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : 14),
              child: _DayRow(
                day: days[i],
                isToday: i == 0,
                weekMin: weekMin,
                weekMax: weekMax,
              ),
            ),
        ],
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  final DailyForecast day;
  final bool isToday;
  final double weekMin;
  final double weekMax;

  const _DayRow({
    required this.day,
    required this.isToday,
    required this.weekMin,
    required this.weekMax,
  });

  @override
  Widget build(BuildContext context) {
    final style = weatherStyle(day.weatherCode);

    return Row(
      children: [
        SizedBox(
          width: 48,
          child: Text(
            isToday ? 'Today' : weekdayShort(day.date),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 36,
          child: Column(
            children: [
              Icon(style.icon, size: 24),
              if (day.rainChance >= 30)
                Text(
                  '${day.rainChance}%',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Pallete.rainColor,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 32,
          child: Text(
            formatTemp(day.min),
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 15, color: Pallete.hintColor),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _RangeBar(
            min: weekMin,
            max: weekMax,
            low: day.min,
            high: day.max,
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 32,
          child: Text(
            formatTemp(day.max),
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _RangeBar extends StatelessWidget {
  final double min;
  final double max;
  final double low;
  final double high;

  const _RangeBar({
    required this.min,
    required this.max,
    required this.low,
    required this.high,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final span = (max - min) <= 0 ? 1.0 : (max - min);

        final barWidth = (((high - low) / span) * width)
            .clamp(8.0, width)
            .toDouble();
        final left = (((low - min) / span) * width)
            .clamp(0.0, width - barWidth)
            .toDouble();

        return SizedBox(
          height: 6,
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Pallete.borderColor,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              Positioned(
                left: left,
                width: barWidth,
                top: 0,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: Pallete.brandGradient,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
