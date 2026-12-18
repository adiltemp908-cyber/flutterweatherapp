part of 'weather_bloc.dart';

@immutable
sealed class WeatherEvent {}


final class WeatherLocationRequested extends WeatherEvent {}



final class WeatherPlaceSelected extends WeatherEvent {
  final Place place;
  WeatherPlaceSelected(this.place);
}



final class WeatherRefreshed extends WeatherEvent {}
