import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';

import 'screens/home_screen.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init();
  runApp(const MatrittoApp());
}

class MatrittoApp extends StatelessWidget {
  const MatrittoApp({super.key});

  @override
  Widget build(BuildContext context) {
    const navyColor = Color(0xFF0F172A);
    const pinkColor = Color(0xFFEC4899);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'মাতৃত্ব',
      locale: const Locale('bn', 'BD'),
      supportedLocales: const [Locale('bn', 'BD'), Locale('en', 'US')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: GoogleFonts.hindSiliguri().fontFamily,
        colorScheme: ColorScheme.fromSeed(
          seedColor: pinkColor,
          primary: pinkColor,
          secondary: navyColor,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: navyColor,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
