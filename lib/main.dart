import 'package:flutter/material.dart';

import 'models/court.dart';
import 'models/reservation.dart';
import 'screens/admin_home_screen.dart';
import 'screens/admin_login_screen.dart';
import 'screens/booking_details_screen.dart';
import 'screens/booking_screen.dart';
import 'screens/court_details_screen.dart';
import 'screens/court_form_screen.dart';
import 'screens/login_screen.dart';
import 'screens/player_home_screen.dart';
import 'screens/register_screen.dart';
import 'theme/app_colors.dart';

void main() {
  runApp(const PadelPointApp());
}

class PadelPointApp extends StatelessWidget {
  const PadelPointApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PadelPoint',
      debugShowCheckedModeBanner: false,
      // One PadelPoint theme for the whole app (colours, buttons, text fields)
      theme: ThemeData(
        colorSchemeSeed: AppColors.primary,
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.text,
          elevation: 0,
          titleTextStyle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.text,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 50),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.text,
            minimumSize: const Size(double.infinity, 50),
            side: const BorderSide(color: AppColors.border),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border),
          ),
        ),
      ),
      // Named routes: every screen is declared here once
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginScreen(),
        '/admin-login': (context) => const AdminLoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/player-home': (context) => const PlayerHomeScreen(),
        '/admin-home': (context) => const AdminHomeScreen(),
        '/court-details': (context) => const CourtDetailsScreen(),
        '/booking': (context) => BookingScreen(
              court: ModalRoute.of(context)!.settings.arguments as Court,
            ),
        '/booking-details': (context) => BookingDetailsScreen(
              reservation:
                  ModalRoute.of(context)!.settings.arguments as Reservation,
            ),
        '/court-form': (context) => CourtFormScreen(
              court: ModalRoute.of(context)!.settings.arguments as Court?,
            ),
      },
    );
  }
}
