import 'package:flutter/material.dart';


class WeatherStyle {
  final String label;
  final IconData icon;
  final Color tint;
  const WeatherStyle(this.label, this.icon, this.tint);
}

const _sunTint = Color.fromRGBO(96, 58, 138, 1);
const _nightTint = Color.fromRGBO(34, 40, 96, 1);
const _cloudTint = Color.fromRGBO(58, 64, 96, 1);
const _fogTint = Color.fromRGBO(70, 70, 88, 1);
const _rainTint = Color.fromRGBO(30, 62, 104, 1);
const _snowTint = Color.fromRGBO(62, 88, 118, 1);
const _stormTint = Color.fromRGBO(52, 36, 92, 1);


WeatherStyle weatherStyle(int code, {bool isDay = true}) {
  final clearIcon = isDay ? Icons.wb_sunny : Icons.nightlight_round;
  final clearTint = isDay ? _sunTint : _nightTint;

  switch (code) {
    case 0:
      return WeatherStyle('Clear sky', clearIcon, clearTint);
    case 1:
      return WeatherStyle('Mainly clear', clearIcon, clearTint);
    case 2:
      return WeatherStyle(
        'Partly cloudy',
        isDay ? Icons.wb_cloudy : Icons.nights_stay,
        _cloudTint,
      );
    case 3:
      return const WeatherStyle('Overcast', Icons.cloud, _cloudTint);
    case 45:
    case 48:
      return const WeatherStyle('Fog', Icons.foggy, _fogTint);
    case 51:
    case 53:
    case 55:
      return const WeatherStyle('Drizzle', Icons.grain, _rainTint);
    case 56:
    case 57:
      return const WeatherStyle('Freezing drizzle', Icons.grain, _rainTint);
    case 61:
      return const WeatherStyle('Light rain', Icons.water_drop, _rainTint);
    case 63:
      return const WeatherStyle('Rain', Icons.water_drop, _rainTint);
    case 65:
      return const WeatherStyle('Heavy rain', Icons.water_drop, _rainTint);
    case 66:
    case 67:
      return const WeatherStyle('Freezing rain', Icons.water_drop, _rainTint);
    case 71:
    case 73:
    case 75:
    case 77:
      return const WeatherStyle('Snow', Icons.cloudy_snowing, _snowTint);
    case 80:
      return const WeatherStyle('Light showers', Icons.water_drop, _rainTint);
    case 81:
      return const WeatherStyle('Showers', Icons.water_drop, _rainTint);
    case 82:
      return const WeatherStyle('Heavy showers', Icons.water_drop, _rainTint);
    case 85:
    case 86:
      return const WeatherStyle(
        'Snow showers',
        Icons.cloudy_snowing,
        _snowTint,
      );
    case 95:
    case 96:
    case 97:
    case 99:
      return const WeatherStyle('Thunderstorm', Icons.thunderstorm, _stormTint);
    default:
      return const WeatherStyle('Unknown', Icons.cloud, _cloudTint);
  }
}

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String weekdayShort(DateTime d) => _weekdays[d.weekday - 1];

String formatDate(DateTime d) =>
    '${weekdayShort(d)}, ${d.day} ${_months[d.month - 1]}';

String _hour12(DateTime t) => (t.hour % 12 == 0 ? 12 : t.hour % 12).toString();
String _amPm(DateTime t) => t.hour < 12 ? 'AM' : 'PM';


String formatHour(DateTime t) => '${_hour12(t)} ${_amPm(t)}';


String formatTime(DateTime t) =>
    '${_hour12(t)}:${t.minute.toString().padLeft(2, '0')} ${_amPm(t)}';

String formatTemp(double t) => '${t.round()}°';
