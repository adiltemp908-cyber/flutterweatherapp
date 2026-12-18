import 'package:flutter/material.dart';
import 'package:flutter_responsive_login_ui/models/weather_models.dart';
import 'package:flutter_responsive_login_ui/pallete.dart';
import 'package:flutter_responsive_login_ui/widgets/gradient_button.dart';
import 'package:geolocator/geolocator.dart';


class WeatherErrorView extends StatelessWidget {
  final String message;
  final WeatherFailureType type;
  final VoidCallback onRetry;
  final VoidCallback onSearch;

  const WeatherErrorView({
    super.key,
    required this.message,
    required this.type,
    required this.onRetry,
    required this.onSearch,
  });

  IconData get _icon {
    switch (type) {
      case WeatherFailureType.locationServicesOff:
      case WeatherFailureType.permissionDeniedForever:
        return Icons.location_off_rounded;
      case WeatherFailureType.permissionDenied:
        return Icons.location_disabled_rounded;
      case WeatherFailureType.network:
        return Icons.wifi_off_rounded;
      case WeatherFailureType.generic:
        return Icons.error_outline_rounded;
    }
  }

  String get _title {
    switch (type) {
      case WeatherFailureType.locationServicesOff:
        return 'Location is turned off';
      case WeatherFailureType.permissionDenied:
        return 'Location permission needed';
      case WeatherFailureType.permissionDeniedForever:
        return 'Location access is blocked';
      case WeatherFailureType.network:
        return 'No connection';
      case WeatherFailureType.generic:
        return 'Something went wrong';
    }
  }

  @override
  Widget build(BuildContext context) {
    final showSettings =
        type == WeatherFailureType.locationServicesOff ||
        type == WeatherFailureType.permissionDeniedForever;
    final showSearch = type != WeatherFailureType.network;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Pallete.cardColor,
              ),
              child: Icon(_icon, size: 40, color: Pallete.gradient2),
            ),
            const SizedBox(height: 24),
            Text(
              _title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                height: 1.4,
                color: Pallete.hintColor,
              ),
            ),
            const SizedBox(height: 28),
            GradientButton(label: 'Try again', onPressed: onRetry),
            if (showSearch) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: onSearch,
                icon: const Icon(Icons.search_rounded),
                label: const Text('Search for a city'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Pallete.whiteColor,
                  minimumSize: const Size.fromHeight(54),
                  side: const BorderSide(color: Pallete.borderColor, width: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
            if (showSettings)
              TextButton(
                onPressed: () {
                  if (type == WeatherFailureType.locationServicesOff) {
                    Geolocator.openLocationSettings();
                  } else {
                    Geolocator.openAppSettings();
                  }
                },
                child: const Text('Open settings'),
              ),
          ],
        ),
      ),
    );
  }
}
