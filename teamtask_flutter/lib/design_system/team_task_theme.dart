// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

final teamTaskThemeMode = ValueNotifier(ThemeMode.light);

abstract final class TaskColors {
  static Color get canvas =>
      _isDark ? const Color(0xFF11141D) : const Color(0xFFF5F7FB);
  static Color get surface => _isDark ? const Color(0xFF1A1F2B) : Colors.white;
  static Color get ink =>
      _isDark ? const Color(0xFFE8ECF5) : const Color(0xFF172033);
  static Color get muted =>
      _isDark ? const Color(0xFFA0AABD) : const Color(0xFF78839A);
  static Color get line =>
      _isDark ? const Color(0xFF303747) : const Color(0xFFE7EAF1);
  static const primary = Color(0xFF4F5FE8);
  static const primaryDark = Color(0xFF3544C6);
  static const indigo = Color(0xFF7C67E8);
  static const green = Color(0xFF1E9B72);
  static const amber = Color(0xFFE39A29);
  static const red = Color(0xFFD95D66);

  static bool get _isDark => teamTaskThemeMode.value == ThemeMode.dark;
}

ThemeData buildTeamTaskTheme({Brightness brightness = Brightness.light}) {
  final isDark = brightness == Brightness.dark;
  final canvas = isDark ? const Color(0xFF11141D) : const Color(0xFFF5F7FB);
  final surface = isDark ? const Color(0xFF1A1F2B) : Colors.white;
  final ink = isDark ? const Color(0xFFE8ECF5) : const Color(0xFF172033);
  final base = ThemeData(
    brightness: brightness,
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: TaskColors.primary,
      brightness: brightness,
      surface: surface,
    ),
    scaffoldBackgroundColor: canvas,
  );

  return base.copyWith(
    textTheme: GoogleFonts.manropeTextTheme(base.textTheme).apply(
      bodyColor: ink,
      displayColor: ink,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: canvas,
      foregroundColor: ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    visualDensity: VisualDensity.standard,
  );
}
