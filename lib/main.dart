import 'package:flutter/material.dart';

import 'views/cine_view.dart';

void main() {
  runApp(const CineTechApp());
}

class CineTechApp extends StatelessWidget {
  const CineTechApp({super.key});

  @override
  Widget build(BuildContext context) {
    const Color rojoPrincipal = Color(0xFFB71C1C);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CineTech',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF4F4F4),

        colorScheme: ColorScheme.fromSeed(
          seedColor: rojoPrincipal,
          primary: rojoPrincipal,
          secondary: const Color(0xFFD32F2F),
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: rojoPrincipal,
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 5,
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: rojoPrincipal,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 18,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: rojoPrincipal, width: 2),
          ),
        ),

        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      home: const CineView(),
    );
  }
}
