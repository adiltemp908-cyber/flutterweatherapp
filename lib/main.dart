import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_responsive_login_ui/app_bloc_observer.dart';
import 'package:flutter_responsive_login_ui/bloc/auth_bloc.dart';
import 'package:flutter_responsive_login_ui/login_screen.dart';
import 'package:flutter_responsive_login_ui/pallete.dart';
import 'package:flutter_responsive_login_ui/repositories/session_storage.dart';
import 'package:flutter_responsive_login_ui/repositories/weather_repository.dart';
import 'package:flutter_responsive_login_ui/weather_screen.dart';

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

  // Look for a saved sign-in BEFORE the first screen is drawn. A signed-in
  // user goes straight to the weather screen and never sees the login
  // screen flash by. This takes only a few milliseconds.
  final session = SessionStorage();
  final signedInEmail = await session.readEmail();

  runApp(MyApp(session: session, signedInEmail: signedInEmail));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.session, this.signedInEmail});

  final SessionStorage session;
  final String? signedInEmail;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (context) => WeatherRepository(),
      child: BlocProvider(
        create: (context) => AuthBloc(session, signedInEmail: signedInEmail),
        child: MaterialApp(
          title: 'Flutter Weather',
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark(useMaterial3: true).copyWith(
            scaffoldBackgroundColor: Pallete.backgroundColor,
            colorScheme: const ColorScheme.dark(
              primary: Pallete.gradient2,
              surface: Pallete.backgroundColor,
            ),
          ),
          home: signedInEmail == null
              ? const LoginScreen()
              : const WeatherScreen(),
        ),
      ),
    );
  }
}
