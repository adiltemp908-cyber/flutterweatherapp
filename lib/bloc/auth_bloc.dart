import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_responsive_login_ui/models/weather_models.dart';
import 'package:flutter_responsive_login_ui/repositories/auth_repository.dart';
import 'package:flutter_responsive_login_ui/repositories/login_history_repository.dart';
import 'package:flutter_responsive_login_ui/repositories/session_storage.dart';
import 'package:flutter_responsive_login_ui/repositories/weather_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(
    this._authRepository,
    this._session,
    this._loginHistoryRepository,
    this._weatherRepository, {
    String? signedInEmail,
  }) : super(
         signedInEmail == null ? AuthInitial() : AuthSuccess(uid: signedInEmail),
       ) {
    on<AuthLoginRequested>(_onAuthLoginRequested);
    on<AuthSignUpRequested>(_onAuthSignUpRequested);
    on<AuthLogoutRequested>(_onAuthLogoutRequested);
    on<AuthSessionResumed>(_onAuthSessionResumed);
    on<AuthErrorCleared>(_onAuthErrorCleared);
  }

  final AuthRepository _authRepository;
  final SessionStorage _session;
  final LoginHistoryRepository _loginHistoryRepository;
  final WeatherRepository _weatherRepository;

  static final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  Future<void> _onAuthLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final email = event.email.trim().toLowerCase();
      final password = event.password;

      if (!_emailRegex.hasMatch(email)) {
        emit(AuthFailure('Enter a valid email address.'));
        return;
      }
      if (password.isEmpty) {
        emit(AuthFailure('Enter your password.'));
        return;
      }

      final session = await _authRepository.signIn(
        email: email,
        password: password,
      );
      await _session.save(session.email);
      emit(AuthSuccess(uid: session.email));
      unawaited(_recordLoginWithLocation(session, action: 'login'));
    } on AuthException catch (e) {
      emit(AuthFailure(e.message));
    } catch (e) {
      emit(AuthFailure(e.toString()));
    }
  }

  Future<void> _onAuthSignUpRequested(
    AuthSignUpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final email = event.email.trim().toLowerCase();
      final password = event.password;

      if (!_emailRegex.hasMatch(email)) {
        emit(AuthFailure('Enter a valid email address.'));
        return;
      }
      if (password.length < 6) {
        emit(AuthFailure('Password must be at least 6 characters.'));
        return;
      }

      final session = await _authRepository.signUp(
        email: email,
        password: password,
      );
      await _session.save(session.email);
      emit(AuthSuccess(uid: session.email));
      unawaited(_recordLoginWithLocation(session, action: 'signup'));
    } on AuthException catch (e) {
      emit(AuthFailure(e.message));
    } catch (e) {
      emit(AuthFailure(e.toString()));
    }
  }

  Future<void> _recordLoginWithLocation(
    AuthSession session, {
    required String action,
  }) async {
    Place? location;
    try {
      location = await _weatherRepository.getCurrentPlace();
    } catch (e) {
      debugPrint('Could not capture login location: $e');
    }

    await _loginHistoryRepository.recordLogin(
      uid: session.uid,
      email: session.email,
      action: action,
      location: location,
    );
  }

  Future<void> _onAuthLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      await _authRepository.signOut();
      await _session.clear();
      emit(AuthInitial());
    } on AuthException catch (e) {
      emit(AuthFailure(e.message));
    } catch (e) {
      emit(AuthFailure(e.toString()));
    }
  }

  void _onAuthSessionResumed(
    AuthSessionResumed event,
    Emitter<AuthState> emit,
  ) {
    final uid = _authRepository.currentUserId;
    final email = _authRepository.currentUserEmail;
    if (uid == null || email == null) return;

    unawaited(
      _recordLoginWithLocation(
        AuthSession(uid: uid, email: email),
        action: 'session_resume',
      ),
    );
  }

  void _onAuthErrorCleared(AuthErrorCleared event, Emitter<AuthState> emit) {
    if (state is AuthFailure) {
      emit(AuthInitial());
    }
  }
}
