
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'constants.dart';
import 'firebase_options.dart';


import 'screens/home_screen.dart';
import 'screens/map_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/add_report_screen.dart';
import 'screens/my_report_screen.dart';
import 'screens/admin_screen.dart';
import 'screens/city_insights_screen.dart';
import 'screens/login_screen.dart';
import 'screens/sign_up_screen.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const SmartCityApp());
}

class SmartCityApp extends StatelessWidget {
  const SmartCityApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'City Fix',

      theme: ThemeData(
        useMaterial3: true,

        scaffoldBackgroundColor: kBackgroundColor,

        colorScheme: ColorScheme.fromSeed(
          seedColor: kPrimaryBurgundy,
          primary: kPrimaryBurgundy,
          secondary: kRoseBurgundy,
          surface: kWhite,
          error: kRed,
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: kBackgroundColor,
          foregroundColor: kTextColor,
          elevation: 0,
          centerTitle: false,
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kPrimaryBurgundy,
            foregroundColor: kWhite,
            minimumSize: const Size(double.infinity, kButtonHeight),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(kDefaultRadius),
            ),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: kWhite,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(kDefaultRadius),
            borderSide: const BorderSide(color: kBorderColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(kDefaultRadius),
            borderSide: const BorderSide(color: kBorderColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(kDefaultRadius),
            borderSide: const BorderSide(
              color: kPrimaryBurgundy,
              width: 1.5,
            ),
          ),
          labelStyle: const TextStyle(
            color: kSecondaryTextColor,
          ),
        ),

        cardTheme: CardThemeData(
          color: kWhite,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kDefaultRadius),
            side: const BorderSide(color: kBorderColor),
          ),
        ),

        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: kPrimaryBurgundy,
        ),

        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: kPrimaryBurgundy,
          foregroundColor: kWhite,
        ),

        navigationBarTheme: const NavigationBarThemeData(
          backgroundColor: kWhite,
          indicatorColor: kSoftPink,
          elevation: 0,
        ),

        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
            TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
          },
        ),
      ),

      home:  SplashScreen(
        nextScreen: AuthGate(),
      ),


      routes: {
        HomeScreen.id: (context) => HomeScreen(),
        AddReportScreen.id: (context) => AddReportScreen(),
        MapScreen.id: (context) => MapScreen(),
        ProfileScreen.id: (context) => ProfileScreen(),
        MyReportsScreen.id: (context) => MyReportsScreen(),
        AdminScreen.id: (context) => AdminScreen(),
        CityInsightsScreen.id: (context) => CityInsightsScreen(),
        LoginScreen.id: (context) => LoginScreen(),
        SignUpScreen.id: (context) => SignUpScreen(),
      },
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  static const String adminUid =
      "0bByKtX3RqTG0C8mF0JbPfaa6tC2";

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final user = snapshot.data;

        if (user == null) {
          return const LoginScreen();
        }

        if (user.uid == adminUid) {
          return const AdminScreen();
        }

        return const HomeScreen();
      },
    );
  }
}
