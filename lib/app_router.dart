import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_responsive_login_ui/bloc/auth_bloc.dart';
import 'package:flutter_responsive_login_ui/login_screen.dart';
import 'package:flutter_responsive_login_ui/weather_screen.dart';
import 'package:go_router/go_router.dart';

abstract final class AppRoutes {
  static const login = '/login';
  static const weather = '/weather';
}

/// Bridges [AuthBloc] state changes into a [ChangeNotifier] for [GoRouter].
///
/// Only flips auth status on [AuthSuccess] and [AuthInitial] so [AuthLoading]
/// and [AuthFailure] keep the user on the current screen (preserving the login
/// error banner and the logout loading overlay).
class AuthRouterRefresh extends ChangeNotifier {
  AuthRouterRefresh(AuthBloc authBloc)
    : _isLoggedIn = authBloc.state is AuthSuccess {
    _subscription = authBloc.stream.listen((state) {
      final next = switch (state) {
        AuthSuccess() => true,
        AuthInitial() => false,
        AuthLoading() || AuthFailure() => _isLoggedIn,
      };
      if (next != _isLoggedIn) {
        _isLoggedIn = next;
        notifyListeners();
      }
    });
  }

  late final StreamSubscription<AuthState> _subscription;
  bool _isLoggedIn;

  bool get isLoggedIn => _isLoggedIn;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

GoRouter createAppRouter(AuthRouterRefresh authRefresh) {
  return GoRouter(
    initialLocation: authRefresh.isLoggedIn
        ? AppRoutes.weather
        : AppRoutes.login,
    refreshListenable: authRefresh,
    redirect: (context, state) {
      final loggedIn = authRefresh.isLoggedIn;
      final onLogin = state.matchedLocation == AppRoutes.login;

      if (!loggedIn && !onLogin) return AppRoutes.login;
      if (loggedIn && onLogin) return AppRoutes.weather;
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        redirect: (context, state) =>
            authRefresh.isLoggedIn ? AppRoutes.weather : AppRoutes.login,
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.weather,
        builder: (context, state) => const WeatherScreen(),
      ),
    ],
  );
}
