import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'screens/splash_screen.dart';
import 'services/api_service.dart';

void main() {
  runApp(ChangeNotifierProvider(create: (_) => AppState(), child: const MyApp()));
}

class AppState extends ChangeNotifier {
  final ApiService api = ApiService();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static const navy = Color(0xFF123B78);
  static const royal = Color(0xFF1E5AAF);
  static const gold = Color(0xFFF2C94C);
  static const surface = Color(0xFFF4F6FA);

  @override
  Widget build(BuildContext context) {
    final baseScheme = ColorScheme.fromSeed(seedColor: navy, brightness: Brightness.light);
    final colorScheme = baseScheme.copyWith(primary: navy, secondary: gold, surface: surface);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Manajemen Ruang UHN',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: surface,
        textTheme: GoogleFonts.poppinsTextTheme(),
        appBarTheme: const AppBarTheme(
          backgroundColor: navy,
          foregroundColor: Colors.white,
          centerTitle: false,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 1,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: ButtonStyle(
            backgroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) return const Color(0xFFE1E5EC);
              return navy;
            }),
            foregroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) return const Color(0xFF7A8392);
              return Colors.white;
            }),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE3E8F0))),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}
