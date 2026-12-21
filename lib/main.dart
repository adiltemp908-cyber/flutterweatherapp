import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_responsive_login_ui/app_bloc_observer.dart';
import 'package:flutter_responsive_login_ui/app_router.dart';
import 'package:flutter_responsive_login_ui/bloc/auth_bloc.dart';
import 'package:flutter_responsive_login_ui/firebase_options.dart';
import 'package:flutter_responsive_login_ui/pallete.dart';
import 'package:flutter_responsive_login_ui/repositories/auth_repository.dart';
import 'package:flutter_responsive_login_ui/repositories/login_history_repository.dart';
import 'package:flutter_responsive_login_ui/repositories/session_storage.dart';
import 'package:flutter_responsive_login_ui/repositories/weather_repository.dart';
import 'package:go_router/go_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Bloc.observer = AppBlocObserver();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );

  final options = DefaultFirebaseOptions.currentPlatform;
  final isFirebaseConfigured = !options.apiKey.startsWith('YOUR_');
  if (isFirebaseConfigured) {
    try {
      await Firebase.initializeApp(options: options);
    } catch (e) {
      debugPrint('Firebase initialization failed: $e');
    }
  } else {
    debugPrint(
      'Firebase is using placeholder options. Run "flutterfire configure".',
    );
  }

  final authRepository = AuthRepository();
  final loginHistoryRepository = LoginHistoryRepository();
  final weatherRepository = WeatherRepository();
  final session = SessionStorage();
  final signedInEmail = Firebase.apps.isNotEmpty
      ? (authRepository.currentUserEmail ?? await session.readEmail())
      : null;

  runApp(
    MyApp(
      authRepository: authRepository,
      loginHistoryRepository: loginHistoryRepository,
      weatherRepository: weatherRepository,
      session: session,
      signedInEmail: signedInEmail,
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    required this.authRepository,
    required this.loginHistoryRepository,
    required this.weatherRepository,
    required this.session,
    this.signedInEmail,
  });

  final AuthRepository authRepository;
  final LoginHistoryRepository loginHistoryRepository;
  final WeatherRepository weatherRepository;
  final SessionStorage session;
  final String? signedInEmail;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AuthBloc _authBloc;
  late final AuthRouterRefresh _authRefresh;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authBloc = AuthBloc(
      widget.authRepository,
      widget.session,
      widget.loginHistoryRepository,
      widget.weatherRepository,
      signedInEmail: widget.signedInEmail,
    );
    if (widget.signedInEmail != null) {
      _authBloc.add(AuthSessionResumed());
    }
    _authRefresh = AuthRouterRefresh(_authBloc);
    _router = createAppRouter(_authRefresh);
  }

  @override
  void dispose() {
    _router.dispose();
    _authRefresh.dispose();
    _authBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: widget.authRepository),
        RepositoryProvider.value(value: widget.loginHistoryRepository),
        RepositoryProvider.value(value: widget.weatherRepository),
      ],
      child: BlocProvider.value(
        value: _authBloc,
        child: MaterialApp.router(
          title: 'Flutter Weather',
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark(useMaterial3: true).copyWith(
            scaffoldBackgroundColor: Pallete.backgroundColor,
            colorScheme: const ColorScheme.dark(
              primary: Pallete.gradient2,
              surface: Pallete.backgroundColor,
            ),
          ),
          routerConfig: _router,
        ),
      ),
    );
  }
}
