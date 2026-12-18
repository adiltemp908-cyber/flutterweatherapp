import 'dart:math' as math;

enum WeatherFailureType {
  locationServicesOff,
  permissionDenied,
  permissionDeniedForever,
  network,
  generic,
}

class WeatherException implements Exception {
  final String message;
  final WeatherFailureType type;
  const WeatherException(
    this.message, [
    this.type = WeatherFailureType.generic,
  ]);

  @override
  String toString() => message;
}

class Place {
  final String name;
  final String subtitle;
  final double latitude;
  final double longitude;

  const Place({
    required this.name,
    this.subtitle = '',
    required this.latitude,
    required this.longitude,
  });
}

class CurrentWeather {
  final DateTime time;
  final double temperature;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final double pressure;
  final int weatherCode;
  final bool isDay;

  const CurrentWeather({
    required this.time,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.pressure,
    required this.weatherCode,
    required this.isDay,
  });
}

class HourlyForecast {
  final DateTime time;
  final double temperature;
  final int weatherCode;
  final bool isDay;
  final int rainChance;

  const HourlyForecast({
    required this.time,
    required this.temperature,
    required this.weatherCode,
    required this.isDay,
    required this.rainChance,
  });
}

class DailyForecast {
  final DateTime date;
  final int weatherCode;
  final double min;
  final double max;
  final int rainChance;

  const DailyForecast({
    required this.date,
    required this.weatherCode,
    required this.min,
    required this.max,
    required this.rainChance,
  });
}

class WeatherData {
  final Place place;
  final CurrentWeather current;
  final List<HourlyForecast> hourly;
  final List<DailyForecast> daily;
  final DateTime sunrise;
  final DateTime sunset;
  final double uvIndex;

  const WeatherData({
    required this.place,
    required this.current,
    required this.hourly,
    required this.daily,
    required this.sunrise,
    required this.sunset,
    required this.uvIndex,
  });

  
  
  
  factory WeatherData.fromJson(Place place, Map<String, dynamic> json) {
    final cur = json['current'] as Map<String, dynamic>;
    final hourly = json['hourly'] as Map<String, dynamic>;
    final daily = json['daily'] as Map<String, dynamic>;

    double d(dynamic v) => (v as num?)?.toDouble() ?? 0;
    int i(dynamic v) => (v as num?)?.toInt() ?? 0;

    final currentTime = cur['time'] as String;
    final current = CurrentWeather(
      time: DateTime.parse(currentTime),
      temperature: d(cur['temperature_2m']),
      feelsLike: d(cur['apparent_temperature']),
      humidity: i(cur['relative_humidity_2m']),
      windSpeed: d(cur['wind_speed_10m']),
      pressure: d(cur['pressure_msl']),
      weatherCode: i(cur['weather_code']),
      isDay: i(cur['is_day']) == 1,
    );

    final hTimes = (hourly['time'] as List).cast<String>();
    final hTemps = hourly['temperature_2m'] as List;
    final hCodes = hourly['weather_code'] as List;
    final hDay = hourly['is_day'] as List;
    final hRain = hourly['precipitation_probability'] as List;

    
    final currentHour = currentTime.substring(0, 13);
    var start = hTimes.indexWhere(
      (t) => t.substring(0, 13).compareTo(currentHour) >= 0,
    );
    if (start < 0) start = 0;
    final end = math.min(start + 24, hTimes.length);

    final hourlyList = <HourlyForecast>[
      for (var k = start; k < end; k++)
        HourlyForecast(
          time: DateTime.parse(hTimes[k]),
          temperature: d(hTemps[k]),
          weatherCode: i(hCodes[k]),
          isDay: i(hDay[k]) == 1,
          rainChance: i(hRain[k]),
        ),
    ];

    final dTimes = (daily['time'] as List).cast<String>();
    final dailyList = <DailyForecast>[
      for (var k = 0; k < dTimes.length; k++)
        DailyForecast(
          date: DateTime.parse(dTimes[k]),
          weatherCode: i((daily['weather_code'] as List)[k]),
          min: d((daily['temperature_2m_min'] as List)[k]),
          max: d((daily['temperature_2m_max'] as List)[k]),
          rainChance: i((daily['precipitation_probability_max'] as List)[k]),
        ),
    ];

    return WeatherData(
      place: place,
      current: current,
      hourly: hourlyList,
      daily: dailyList,
      sunrise: DateTime.parse((daily['sunrise'] as List).first as String),
      sunset: DateTime.parse((daily['sunset'] as List).first as String),
      uvIndex: d((daily['uv_index_max'] as List).first),
    );
  }
}
