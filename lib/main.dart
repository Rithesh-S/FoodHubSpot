import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const YumAIApp());
}

class YumAIApp extends StatelessWidget {
  const YumAIApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'YumAI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFFE53935), // Spicy Red
        scaffoldBackgroundColor: const Color(0xFFFFF9F4), // Cream
        colorScheme: ColorScheme.fromSwatch().copyWith(
          primary: const Color(0xFFE53935),
          secondary: const Color(0xFFFB8C00), // Saffron Orange
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFE53935),
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFB8C00),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      home: const LoginScreen(),
    );
  }
}