import 'package:flutter/material.dart';

class AppTheme {
  static const Color cafeOscuro = Color(0xFF3E2723);
  static const Color cafeMedio = Color(0xFF6D4C41);
  static const Color cafeClaro = Color(0xFFA1887F);
  static const Color cafeCrema = Color(0xFFEFEBE9);
  static const Color cafeFondo = Color(0xFFF5F5F5);
  static const Color textoNegro = Colors.black87;
  static const Color textoBlanco = Colors.white;
  static Color get textoGris => Colors.black87.withOpacity(0.8);

  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    primaryColor: cafeMedio,
    scaffoldBackgroundColor: cafeFondo,
    colorScheme: ColorScheme.light(
      primary: cafeMedio,
      secondary: cafeOscuro,
      surface: Colors.white,
      onPrimary: textoBlanco,
      onSecondary: textoBlanco,
      onSurface: textoNegro,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: cafeOscuro,
      foregroundColor: textoBlanco,
      elevation: 2,
      centerTitle: true,
      iconTheme: IconThemeData(color: textoBlanco),
      titleTextStyle: TextStyle(color: textoBlanco, fontSize: 20, fontWeight: FontWeight.bold),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 3,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: cafeClaro)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: cafeClaro)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: cafeMedio, width: 2)),
      errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.red)),
      labelStyle: const TextStyle(color: textoNegro),
      prefixIconColor: cafeMedio,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: cafeMedio,
        foregroundColor: textoBlanco,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: cafeMedio,
        side: const BorderSide(color: cafeMedio),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    iconTheme: const IconThemeData(color: cafeOscuro),
    textTheme: const TextTheme(
      titleLarge: TextStyle(color: cafeOscuro, fontWeight: FontWeight.bold, fontSize: 20),
      titleMedium: TextStyle(color: cafeOscuro, fontWeight: FontWeight.w600, fontSize: 16),
      bodyLarge: TextStyle(color: textoNegro, fontSize: 16),
      bodyMedium: TextStyle(color: Colors.black54, fontSize: 14),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: cafeCrema,
      selectedColor: cafeMedio,
      labelStyle: const TextStyle(color: textoNegro),
      secondaryLabelStyle: const TextStyle(color: textoBlanco),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
  );
}