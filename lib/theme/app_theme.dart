import 'package:flutter/material.dart';

class AppTheme {
  // 🎨 Paleta Café Principal
  static const Color cafeOscuro = Color(0xFF3E2723);
  static const Color cafeMedio = Color(0xFF6D4C41);
  static const Color cafeClaro = Color(0xFFA1887F);
  static const Color cafeCrema = Color(0xFFEFEBE9);
  static const Color cafeFondo = Color(0xFFF5F5F5);
  static const Color textoNegro = Colors.black87;
  static const Color textoBlanco = Colors.white;

  // 🎨 Colores para Admin (estados)
  static const Color adminSuccess = Color(0xFF2E7D32);  // Verde café
  static const Color adminWarning = Color(0xFFEF6C00);  // Naranja café
  static const Color adminDanger = Color(0xFFC62828);   // Rojo café
  static const Color adminInfo = Color(0xFF1565C0);     // Azul café (para info)

  // 🎨 Gradientes para Admin
  static const LinearGradient gradienteAdmin = LinearGradient(
    colors: [cafeMedio, cafeOscuro],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient gradienteSuccess = LinearGradient(
    colors: [adminSuccess, Color(0xFF43A047)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient gradienteWarning = LinearGradient(
    colors: [adminWarning, Color(0xFFFF9800)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient gradienteDanger = LinearGradient(
    colors: [adminDanger, Color(0xFFE53935)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static ThemeData get adminTheme => ThemeData(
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
    appBarTheme: AppBarTheme(
      backgroundColor: cafeOscuro,
      foregroundColor: textoBlanco,
      elevation: 0,
      centerTitle: true,
      iconTheme: const IconThemeData(color: textoBlanco),
      titleTextStyle: const TextStyle(color: textoBlanco, fontSize: 20, fontWeight: FontWeight.bold),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 2,
      shadowColor: cafeOscuro.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: cafeMedio,
        foregroundColor: textoBlanco,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: cafeMedio,
        side: const BorderSide(color: cafeMedio),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.grey.shade50,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: cafeClaro)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: cafeClaro)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: cafeMedio, width: 2)),
      labelStyle: const TextStyle(color: textoNegro),
      prefixIconColor: cafeMedio,
    ),
    iconTheme: const IconThemeData(color: cafeOscuro),
    textTheme: const TextTheme(
      titleLarge: TextStyle(color: cafeOscuro, fontWeight: FontWeight.bold, fontSize: 20),
      titleMedium: TextStyle(color: cafeOscuro, fontWeight: FontWeight.w600, fontSize: 16),
      bodyLarge: TextStyle(color: textoNegro, fontSize: 16),
      bodyMedium: TextStyle(color: Colors.black54, fontSize: 14),
    ),
  );
  // Agrega al final de AppTheme en app_theme.dart:

  // 🎨 Widgets reutilizables para usuario
  static BoxDecoration cardDecoration({Color? color, double elevation = 2}) => BoxDecoration(
    color: color ?? Colors.white,
    borderRadius: BorderRadius.circular(12),
    boxShadow: [BoxShadow(color: cafeOscuro.withOpacity(0.08 * elevation), blurRadius: 15 * elevation, offset: Offset(0, 4 * elevation))],
  );

  static BoxDecoration gradientBox({required Color startColor, required Color endColor}) => BoxDecoration(
    gradient: LinearGradient(colors: [startColor, endColor], begin: Alignment.topLeft, end: Alignment.bottomRight),
    borderRadius: BorderRadius.circular(12),
  );

  static EdgeInsets cardPadding = const EdgeInsets.all(16);
  static BorderRadius cardRadius = BorderRadius.circular(12);
  
  // Animaciones
  static Duration animDuration = const Duration(milliseconds: 300);
  static Curve animCurve = Curves.easeOut;
}