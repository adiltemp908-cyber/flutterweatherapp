import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_responsive_login_ui/bloc/auth_bloc.dart';
import 'package:flutter_responsive_login_ui/bloc/weather_bloc.dart';
import 'package:flutter_responsive_login_ui/login_screen.dart';
import 'package:flutter_responsive_login_ui/models/weather_models.dart';
import 'package:flutter_responsive_login_ui/pallete.dart';
import 'package:flutter_responsive_login_ui/repositories/weather_repository.dart';
import 'package:flutter_responsive_login_ui/utils/weather_style.dart';
import 'package:flutter_responsive_login_ui/widgets/daily_forecast.dart';
import 'package:flutter_responsive_login_ui/widgets/hourly_forecast.dart';
import 'package:flutter_responsive_login_ui/widgets/place_search_sheet.dart';
import 'package:flutter_responsive_login_ui/widgets/soft_stretch.dart';
import 'package:flutter_responsive_login_ui/widgets/weather_error_view.dart';
import 'package:flutter_responsive_login_ui/widgets/weather_hero.dart';
import 'package:flutter_responsive_login_ui/widgets/weather_stats.dart';



class WeatherScreen extends StatelessWidget {
  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          WeatherBloc(context.read<WeatherRepository>())
            ..add(WeatherLocationRequested()),
      child: const _WeatherView(),
    );
  }
}

class _WeatherView extends StatelessWidget {
  const _WeatherView();

  Future<void> _openSearch(BuildContext context) async {
    final place = await showModalBottomSheet<Place>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const PlaceSearchSheet(),
    );
    if (place != null && context.mounted) {
      context.read<WeatherBloc>().add(WeatherPlaceSelected(place));
    }
  }

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<WeatherBloc>();
    final done = bloc.stream.firstWhere((s) => s is! WeatherLoading);
    bloc.add(WeatherRefreshed());
    await done.timeout(
      const Duration(seconds: 25),
      onTimeout: () => bloc.state,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthInitial) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const LoginScreen()),
            (route) => false,
          );
        }
      },
      child: BlocBuilder<WeatherBloc, WeatherState>(
        builder: (context, state) {
          final loaded = state is WeatherLoaded ? state : null;
          final tint = loaded == null
              ? Pallete.backgroundColor
              : weatherStyle(
                  loaded.data.current.weatherCode,
                  isDay: loaded.data.current.isDay,
                ).tint;

          final Widget body;
          if (state is WeatherLoaded) {
            body = _Content(
              key: ValueKey(
                '${state.data.place.latitude},${state.data.place.longitude}',
              ),
              state: state,
              onRefresh: () => _refresh(context),
            );
          } else if (state is WeatherFailure) {
            body = WeatherErrorView(
              key: const ValueKey('error'),
              message: state.message,
              type: state.type,
              onRetry: () =>
                  context.read<WeatherBloc>().add(WeatherLocationRequested()),
              onSearch: () => _openSearch(context),
            );
          } else {
            final message = state is WeatherLoading
                ? state.message
                : 'Loading…';
            body = _LoadingView(
              key: const ValueKey('loading'),
              message: message,
            );
          }

          return Scaffold(
            body: Stack(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 600),
                  decoration: BoxDecoration(gradient: Pallete.backdrop(tint)),
                  child: SafeArea(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: Column(
                          children: [
                            _TopBar(
                              place: loaded?.data.place,
                              onSearch: () => _openSearch(context),
                              onLocate: () => context.read<WeatherBloc>().add(
                                WeatherLocationRequested(),
                              ),
                            ),
                            Expanded(
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 350),
                                child: body,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                
                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, authState) {
                    if (authState is! AuthLoading)
                      return const SizedBox.shrink();
                    return const Stack(
                      children: [
                        ModalBarrier(
                          dismissible: false,
                          color: Color.fromRGBO(0, 0, 0, 0.5),
                        ),
                        Center(child: CircularProgressIndicator()),
                      ],
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final Place? place;
  final VoidCallback onSearch;
  final VoidCallback onLocate;

  const _TopBar({
    required this.place,
    required this.onSearch,
    required this.onLocate,
  });

  @override
  Widget build(BuildContext context) {
    final place = this.place;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 0),
      child: Row(
        children: [
          Expanded(
            child: place == null
                ? const Padding(
                    padding: EdgeInsets.only(left: 8),
                    child: Text(
                      'Weather',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  )
                : InkWell(
                    onTap: onSearch,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            color: Pallete.gradient2,
                            size: 22,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  place.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                if (place.subtitle.isNotEmpty)
                                  Text(
                                    place.subtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Pallete.hintColor,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.expand_more_rounded,
                            color: Pallete.hintColor,
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
          IconButton(
            tooltip: 'Search for a city',
            icon: const Icon(Icons.search_rounded),
            onPressed: onSearch,
          ),
          IconButton(
            tooltip: 'Use my location',
            icon: const Icon(Icons.my_location_rounded),
            onPressed: onLocate,
          ),
          PopupMenuButton<String>(
            tooltip: 'More',
            icon: const Icon(Icons.more_vert_rounded),
            color: Pallete.surfaceColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            onSelected: (value) {
              if (value == 'logout') {
                context.read<AuthBloc>().add(AuthLogoutRequested());
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout_rounded, size: 20),
                    SizedBox(width: 12),
                    Text('Sign out'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Content extends StatelessWidget {
  final WeatherLoaded state;
  final Future<void> Function() onRefresh;

  const _Content({super.key, required this.state, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final data = state.data;

    return RefreshIndicator(
      color: Pallete.gradient2,
      backgroundColor: Pallete.surfaceColor,
      onRefresh: onRefresh,
      
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(overscroll: false),
        child: SoftStretch(
          child: ListView(
            physics: const ClampingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              if (state.notice != null) _NoticeBanner(message: state.notice!),
              WeatherHero(data: data),
              const SizedBox(height: 28),
              HourlyForecastCard(hours: data.hourly),
              const SizedBox(height: 16),
              DailyForecastCard(days: data.daily),
              const SizedBox(height: 16),
              WeatherStats(data: data),
              const SizedBox(height: 24),
              const Center(
                child: Text(
                  'Weather by Open-Meteo.com  ·  Places by GeoNames',
                  style: TextStyle(fontSize: 12, color: Pallete.hintColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoticeBanner extends StatelessWidget {
  final String message;
  const _NoticeBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Pallete.errorBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Pallete.errorColor),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.info_outline, color: Pallete.errorColor, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Pallete.errorColor,
                  fontSize: 14,
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  final String message;
  const _LoadingView({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 44,
            height: 44,
            child: CircularProgressIndicator(strokeWidth: 3.2),
          ),
          const SizedBox(height: 20),
          Text(
            message,
            style: const TextStyle(fontSize: 16, color: Pallete.hintColor),
          ),
        ],
      ),
    );
  }
}
