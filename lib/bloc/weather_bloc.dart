import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_responsive_login_ui/models/weather_models.dart';
import 'package:flutter_responsive_login_ui/repositories/weather_repository.dart';

part 'weather_event.dart';
part 'weather_state.dart';

class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  WeatherBloc(this._repository) : super(WeatherInitial()) {
    on<WeatherLocationRequested>(_onLocationRequested);
    on<WeatherPlaceSelected>(_onPlaceSelected);
    on<WeatherRefreshed>(_onRefreshed);
  }

  final WeatherRepository _repository;

  
  
  int _requestId = 0;
  WeatherData? _lastData;

  Future<void> _onLocationRequested(
    WeatherLocationRequested event,
    Emitter<WeatherState> emit,
  ) async {
    final id = ++_requestId;
    emit(WeatherLoading('Finding your location…'));
    try {
      final place = await _repository.getCurrentPlace();
      if (id != _requestId) return;
      emit(WeatherLoading('Fetching the forecast…'));
      final data = await _repository.fetchWeather(place);
      if (id != _requestId) return;
      _lastData = data;
      emit(WeatherLoaded(data));
    } catch (e) {
      if (id != _requestId) return;
      _fail(e, emit);
    }
  }

  Future<void> _onPlaceSelected(
    WeatherPlaceSelected event,
    Emitter<WeatherState> emit,
  ) async {
    final id = ++_requestId;
    emit(WeatherLoading('Fetching the forecast…'));
    try {
      final data = await _repository.fetchWeather(event.place);
      if (id != _requestId) return;
      _lastData = data;
      emit(WeatherLoaded(data));
    } catch (e) {
      if (id != _requestId) return;
      _fail(e, emit);
    }
  }

  Future<void> _onRefreshed(
    WeatherRefreshed event,
    Emitter<WeatherState> emit,
  ) async {
    final last = _lastData;
    if (last == null) {
      add(WeatherLocationRequested());
      return;
    }

    
    
    final id = ++_requestId;
    try {
      final data = await _repository.fetchWeather(last.place);
      if (id != _requestId) return;
      _lastData = data;
      emit(WeatherLoaded(data));
    } catch (_) {
      if (id != _requestId) return;
      emit(
        WeatherLoaded(
          last,
          notice: 'Couldn’t refresh. Showing your last update.',
        ),
      );
    }
  }

  
  
  void _fail(Object error, Emitter<WeatherState> emit) {
    final message = error is WeatherException
        ? error.message
        : 'Something went wrong. Please try again.';
    final type = error is WeatherException
        ? error.type
        : WeatherFailureType.generic;

    final last = _lastData;
    if (last != null) {
      emit(WeatherLoaded(last, notice: message));
    } else {
      emit(WeatherFailure(message, type));
    }
  }
}
