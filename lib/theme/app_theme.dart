import 'package:flutter/material.dart';

class AppTheme {
  static const Color navy = Color(0xFF000080);
  static const Color navyMid = Color(0xFF434CA8);
  static const Color navySoftWhite = Color(0xFFEEF2FF); // সাদার দিকে নরম ফেইড
  static const Color pink = Color(0xFFEC4899);
  static const Color pinkSoft = Color(0xFFFDF2F8);
  static const Color pinkBorder = Color(0xFFFBCFE8);
  static const Color bgLight = Color(0xFFF7F8FC);
  static const Color textDark = Color(0xFF1E293B);

  // সাব-স্ক্রিনের অ্যাপবারের জন্য হালকা ফেইড গ্রেডিয়েন্ট
  static const LinearGradient navySubtleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [navy, navyMid],
  );

  // হোম স্ক্রিনের মার্জড হেডারের জন্য #000080 থেকে সাদার দিকে নরম ফেইড গ্রেডিয়েন্ট
  static const LinearGradient heroHeaderGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      navy, // বামে মূল #000080
      Color(0xFF232B94), // মাঝে নরম নেভি
      Color(0xFF4650B5), // ডানে পরিমিত ফেইড
    ],
    stops: [0.0, 0.55, 1.0],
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
