import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class AppTheme {
  static const bg = Color(0xFF0B0712);
  static const surface = Color(0xFF120A21);
  static const ink = Color(0xFFF2EEF9);
  static const panel = Color(0x22120A21);

  static const muted = Color(0xFFA69ABF);
  static const gold = Color(0xFFD7B45E);
  static const goldInk = Color(0xFF0B0712);
  static const edge = Color(0x14FFFFFF);

  static const red = Color(0xFFE53935);
  static const orange = Color(0xFFFB8C00);
  static const yellow = Color(0xFFFDD835);
  static const green = Color(0xFF43A047);
  static const blue = Color(0xFF1E88E5);
  static const indigo = Color(0xFF5E35B1);
  static const violet = Color(0xFFB39DDB);

  static double sp(double n) => 8 * n;

  static ThemeData theme = ThemeData(
    useMaterial3: true,

    brightness: Brightness.dark,
    scaffoldBackgroundColor: bg,
    colorScheme: const ColorScheme.dark(
      primary: gold,
      surface: surface,
      background: bg,
      onPrimary: goldInk,
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        side: MaterialStateProperty.all(
          const BorderSide(color: AppTheme.gold, width: 1.5),
        ),
        foregroundColor: MaterialStateProperty.all(AppTheme.gold),
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(backgroundColor: AppTheme.gold),
    ),

    textTheme: const TextTheme(
      titleLarge: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: ink,
      ),
      titleMedium: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: ink,
      ),
      bodyMedium: TextStyle(color: ink),
    ),
  );
}
