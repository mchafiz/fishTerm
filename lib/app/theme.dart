import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData get dark => ThemeData(
        brightness: Brightness.dark,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF61AFEF),
          secondary: Color(0xFF98C379),
          surface: Color(0xFF21252B),
          error: Color(0xFFE06C75),
        ),
        scaffoldBackgroundColor: const Color(0xFF1E2127),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF21252B),
          elevation: 0,
          titleTextStyle: TextStyle(
            fontFamily: 'JetBrainsMono',
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFFABB2BF),
          ),
        ),
        fontFamily: 'JetBrainsMono',
        cardTheme: const CardThemeData(color: Color(0xFF21252B)),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF2C313A),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: Color(0xFF3E4451)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: Color(0xFF3E4451)),
          ),
        ),
      );
}
