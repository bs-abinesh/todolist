import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:todolist/pages/auth/login_screen.dart';
import 'package:todolist/pages/auth/sign_up.dart';
import 'package:todolist/pages/notes/home_screen.dart';
import 'package:todolist/pages/splash_screen.dart';
import 'package:todolist/utils/auth_service.dart';
import 'package:todolist/utils/connectivity_service.dart';
import 'package:todolist/widget/no_internet.dart';

import 'common/common.dart';
import 'config/app_theme.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  final connectivityService = ConnectivityService();
  bool isOffline = false;
  bool isResuming = false;
  bool isInactive = false;
  final AuthService authService = AuthService();

  User? get currentUser => authService.currentUser;

  @override
  void initState() {
    WidgetsBinding.instance.addObserver(this);
    super.initState();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      isInactive = true;
    } else if (state == AppLifecycleState.resumed) {
      isInactive = false;
      isResuming = true;

      Future.delayed(const Duration(seconds: 2), () async {
        isResuming = false;

        final hasInternet = await InternetConnection().hasInternetAccess;
        if (hasInternet && isOffline) {
          isOffline = false;

          final ctx = navigatorKey.currentContext;
          if (ctx == null) return;

          nextRoute(SplashScreen.route);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,

      debugShowCheckedModeBanner: false,
      title: 'TODO List',
      theme: AppTheme.theme,
      home: SplashScreen(),
      navigatorObservers: [ConnectivityNavigatorObserver(connectivityService)],
      routes: {
        SplashScreen.route: (context) => const SplashScreen(),
        LoginScreen.route: (context) => const LoginScreen(),
        RegisterScreen.route: (context) => const RegisterScreen(),
        HomeScreen.route: (context) => const HomeScreen(),
        NoInterNetScreen.route: (context) => const NoInterNetScreen(),
      },
    );
  }
}
