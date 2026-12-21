import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_responsive_login_ui/repositories/auth_repository.dart';
import 'package:flutter_responsive_login_ui/repositories/session_storage.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(
    this._authRepository,
    this._session, {
    String? signedInEmail,
  }) : super(
         signedInEmail == null ? AuthInitial() : AuthSuccess(uid: signedInEmail),
       ) {
    on<AuthLoginRequested>(_onAuthLoginRequested);
    on<AuthSignUpRequested>(_onAuthSignUpRequested);
    on<AuthLogoutRequested>(_onAuthLogoutRequested);
    on<AuthErrorCleared>(_onAuthErrorCleared);
  }

  final AuthRepository _authRepository;
  final SessionStorage _session;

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

      final signedInEmail = await _authRepository.signIn(
        email: email,
        password: password,
      );
      await _session.save(signedInEmail);
      emit(AuthSuccess(uid: signedInEmail));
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

      final createdEmail = await _authRepository.signUp(
        email: email,
        password: password,
      );
      await _session.save(createdEmail);
      emit(AuthSuccess(uid: createdEmail));
    } on AuthException catch (e) {
      emit(AuthFailure(e.message));
    } catch (e) {
      emit(AuthFailure(e.toString()));
    }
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

  void _onAuthErrorCleared(AuthErrorCleared event, Emitter<AuthState> emit) {
    if (state is AuthFailure) {
      emit(AuthInitial());
    }
  }
}
