import 'package:flutter/material.dart';

class AppTheme {
  static const Color navy = Color(0xFF000080);
  static const Color navyFade = Color(0xFF1F1F99); // #000080 থেকে সামান্য ফেইড
  static const Color pink = Color(0xFFEC4899);
  static const Color pinkSoft = Color(0xFFFDF2F8);
  static const Color pinkBorder = Color(0xFFFBCFE8);
  static const Color bgLight = Color(0xFFF6F7FB);
  static const Color textDark = Color(0xFF1E293B);

  // মূল #000080 থেকে সামান্য ফেইড গ্রেডিয়েন্ট
  static const LinearGradient navySubtleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [navy, navyFade],
  );

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Kalpurush',
      scaffoldBackgroundColor: bgLight,
      colorScheme: ColorScheme.fromSeed(
        seedColor: navy,
        primary: navy,
        secondary: pink,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      // কালপুরুষ ফন্টের জন্য আরামদায়ক সাইজ ও লাইন-হাইট
      textTheme: const TextTheme(
        bodyLarge: TextStyle(fontSize: 16.5, height: 1.45, color: textDark),
        bodyMedium: TextStyle(fontSize: 15, height: 1.45, color: textDark),
        titleLarge: TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.bold,
          color: navy,
        ),
        titleMedium: TextStyle(
          fontSize: 17.5,
          fontWeight: FontWeight.bold,
          color: navy,
        ),
      ),
    );
  }
}
