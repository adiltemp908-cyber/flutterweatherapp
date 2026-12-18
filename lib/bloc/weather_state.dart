part of 'weather_bloc.dart';

@immutable
sealed class WeatherState {}

final class WeatherInitial extends WeatherState {}

final class WeatherLoading extends WeatherState {
  final String message;
  WeatherLoading([this.message = 'Loading…']);
}

final class WeatherLoaded extends WeatherState {
  final WeatherData data;

  
  final String? notice;

  WeatherLoaded(this.data, {this.notice});
}

final class WeatherFailure extends WeatherState {
  final String message;
  final WeatherFailureType type;
  WeatherFailure(this.message, [this.type = WeatherFailureType.generic]);
}
