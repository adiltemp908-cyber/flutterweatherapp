import 'dart:async';
import 'dart:convert';

import 'package:flutter_responsive_login_ui/models/weather_models.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;


class WeatherRepository {
  WeatherRepository({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _timeout = Duration(seconds: 15);

  
  Future<Place> getCurrentPlace() async {
    final servicesOn = await Geolocator.isLocationServiceEnabled();
    if (!servicesOn) {
      throw const WeatherException(
        'Location services are turned off on this device.',
        WeatherFailureType.locationServicesOff,
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const WeatherException(
        'Allow location access to see the weather where you are.',
        WeatherFailureType.permissionDenied,
      );
    }
    if (permission == LocationPermission.deniedForever) {
      throw const WeatherException(
        'Location access is blocked. You can turn it on in your phone’s settings.',
        WeatherFailureType.permissionDeniedForever,
      );
    }

    
    final position = await _lastKnownPosition() ?? await _freshPosition();
    if (position != null) {
      return _reverseGeocode(position.latitude, position.longitude);
    }
    return _approximatePlace();
  }

  Future<Position?> _lastKnownPosition() async {
    try {
      final p = await Geolocator.getLastKnownPosition();
      if (p != null &&
          DateTime.now().difference(p.timestamp) < const Duration(hours: 6)) {
        return p;
      }
    } catch (_) {
      
    }
    return null;
  }

  Future<Position?> _freshPosition() async {
    try {
     
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 10),
        ),
      );
    } catch (_) {
      
      return null;
    }
  }

  
  Future<Place> _approximatePlace() async {
    try {
      final uri = Uri.https(
        'api.bigdatacloud.net',
        '/data/reverse-geocode-client',
        {'localityLanguage': 'en'},
      );
      final res = await _client.get(uri).timeout(_timeout);
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        final lat = (json['latitude'] as num?)?.toDouble();
        final lon = (json['longitude'] as num?)?.toDouble();
        if (lat != null && lon != null) {
          return _parsePlace(json, lat, lon, approximate: true) ??
              Place(
                name: 'Approximate location',
                latitude: lat,
                longitude: lon,
              );
        }
      }
    } on TimeoutException {
      throw const WeatherException(
        'The request timed out. Check your connection and try again.',
        WeatherFailureType.network,
      );
    } on http.ClientException {
      throw const WeatherException(
        'Couldn’t reach the internet. Check your connection and try again.',
        WeatherFailureType.network,
      );
    } catch (_) {
      
    }
    throw const WeatherException(
      'Couldn’t find your location. Search for a city instead.',
    );
  }

  
  Place? _parsePlace(
    Map<String, dynamic> json,
    double lat,
    double lon, {
    bool approximate = false,
  }) {
    String text(String key) => (json[key] as String?)?.trim() ?? '';

    final city = text('city');
    final name = city.isNotEmpty ? city : text('locality');
    if (name.isEmpty) return null;

    var subtitle = [
      text('principalSubdivision'),
      text('countryName'),
    ].where((s) => s.isNotEmpty).join(', ');
    if (approximate) {
      subtitle = subtitle.isEmpty ? 'approximate' : '$subtitle · approximate';
    }
    return Place(name: name, subtitle: subtitle, latitude: lat, longitude: lon);
  }

  
  
  Future<Place> _reverseGeocode(double lat, double lon) async {
    try {
      final uri = Uri.https(
        'api.bigdatacloud.net',
        '/data/reverse-geocode-client',
        {
          'latitude': lat.toString(),
          'longitude': lon.toString(),
          'localityLanguage': 'en',
        },
      );
      final res = await _client.get(uri).timeout(_timeout);
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        final place = _parsePlace(json, lat, lon);
        if (place != null) return place;
      }
    } catch (_) {
      
    }
    return Place(name: 'Current location', latitude: lat, longitude: lon);
  }

  
  Future<List<Place>> searchPlaces(String query) async {
    final q = query.trim();
    if (q.length < 2) return [];

    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': q,
      'count': '8',
      'language': 'en',
      'format': 'json',
    });
    final json = await _getJson(uri);

    
    final results = json['results'] as List?;
    if (results == null) return [];

    return results.map((r) {
      final m = r as Map<String, dynamic>;
      final subtitle = [
        m['admin1'],
        m['country'],
      ].whereType<String>().where((s) => s.isNotEmpty).join(', ');
      return Place(
        name: m['name'] as String,
        subtitle: subtitle,
        latitude: (m['latitude'] as num).toDouble(),
        longitude: (m['longitude'] as num).toDouble(),
      );
    }).toList();
  }

  
  Future<WeatherData> fetchWeather(Place place) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': place.latitude.toStringAsFixed(4),
      'longitude': place.longitude.toStringAsFixed(4),
      'current': 'temperature_2m,relative_humidity_2m,apparent_temperature,is_day,weather_code,wind_speed_10m,pressure_msl',
      'hourly': 'temperature_2m,weather_code,is_day,precipitation_probability',
      'daily': 'weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset,uv_index_max,precipitation_probability_max',
      'timezone': 'auto',
      'forecast_days': '7',
    });
    final json = await _getJson(uri);
    try {
      return WeatherData.fromJson(place, json);
    } catch (_) {
      throw const WeatherException(
        'The weather service sent something unexpected. Please try again.',
      );
    }
  }

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    try {
      final res = await _client.get(uri).timeout(_timeout);
      if (res.statusCode != 200) {
        throw const WeatherException(
          'The weather service had a problem. Please try again.',
        );
      }
      return jsonDecode(res.body) as Map<String, dynamic>;
    } on TimeoutException {
      throw const WeatherException(
        'The request timed out. Check your connection and try again.',
        WeatherFailureType.network,
      );
    } on http.ClientException {
      throw const WeatherException(
        'Couldn’t reach the weather service. Check your internet connection.',
        WeatherFailureType.network,
      );
    } on FormatException {
      throw const WeatherException(
        'The weather service sent something unexpected. Please try again.',
      );
    }
  }
}
