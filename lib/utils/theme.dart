import 'package:flutter/material.dart';

// Gaming / e-sport inspired theme — dark with neon accent
const Color kPrimaryColor = Color(0xFF00E5FF); // neon cyan
const Color kAccentColor = Color(0xFFFF2E63); // neon pink
const Color kBgColor = Color(0xFF0A0E27); // deep navy
const Color kSurfaceColor = Color(0xFF1A1F3A); // card background
const Color kTextColor = Color(0xFFE8E8E8);
const Color kMutedColor = Color(0xFF8B92B8);
const Color kWinColor = Color(0xFF00E676);
const Color kLossColor = Color(0xFFFF5252);

ThemeData appTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: kBgColor,
    primaryColor: kPrimaryColor,
    colorScheme: const ColorScheme.dark(
      primary: kPrimaryColor,
      secondary: kAccentColor,
      surface: kSurfaceColor,
      onPrimary: Colors.black,
      onSecondary: Colors.white,
      onSurface: kTextColor,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: kBgColor,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: kTextColor,
        fontSize: 20,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.2,
      ),
    ),
    cardTheme: CardThemeData(
      color: kSurfaceColor,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: kPrimaryColor,
        foregroundColor: Colors.black,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: kSurfaceColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: kPrimaryColor, width: 2),
      ),
      labelStyle: const TextStyle(color: kMutedColor),
    ),
  );
}
