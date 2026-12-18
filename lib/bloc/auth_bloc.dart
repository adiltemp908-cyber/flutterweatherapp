import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_responsive_login_ui/repositories/session_storage.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  /// [signedInEmail] is the saved session found when the app started.
  /// If there is one, the bloc starts out already signed in.
  AuthBloc(this._session, {String? signedInEmail})
    : super(
        signedInEmail == null ? AuthInitial() : AuthSuccess(uid: signedInEmail),
      ) {
    on<AuthLoginRequested>(_onAuthLoginRequested);
    on<AuthLogoutRequested>(_onAuthLogoutRequested);
  }

  final SessionStorage _session;

  // Demo credentials. A real app must check these on a server, never inside
  // the app, because anyone can read them from the app's code.
  static const _allowedEmail = 'adiltemp@gmail.com';
  static const _allowedPassword = 'project_pass';

  static final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  Future<void> _onAuthLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final email = event.email;
      final password = event.password;

      if (!_emailRegex.hasMatch(email)) {
        emit(AuthFailure('Enter a valid email address.'));
        return;
      }

      // Fake network call. Replace with your real API request.
      await Future.delayed(const Duration(seconds: 1));

      if (email.toLowerCase() != _allowedEmail ||
          password != _allowedPassword) {
        emit(AuthFailure('Incorrect email or password.'));
        return;
      }

      // Remember this sign-in on the phone. Only the email is saved,
      // never the password.
      await _session.save(email);
      emit(AuthSuccess(uid: email));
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
      await Future.delayed(const Duration(seconds: 1));
      // Forget the saved sign-in, so the next launch shows the login screen.
      await _session.clear();
      emit(AuthInitial());
    } catch (e) {
      emit(AuthFailure(e.toString()));
    }
  }
}
