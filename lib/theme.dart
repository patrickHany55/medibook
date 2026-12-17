import 'package:flutter/material.dart';

const pagePadding = EdgeInsets.all(16);

ThemeData buildTheme() {
  const primaryColor = Color(0xFF00897B);
  const errorColor = Colors.red;
  final primaryButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: primaryColor,
    foregroundColor: Colors.white,
    minimumSize: const Size(double.infinity, 48),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
  );

  return ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: primaryColor)
        .copyWith(primary: primaryColor, error: errorColor),
    scaffoldBackgroundColor: const Color(0xFFF5F5F5),
    appBarTheme: const AppBarTheme(
      backgroundColor: primaryColor,
      foregroundColor: Colors.white,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(style: primaryButtonStyle),
    filledButtonTheme: FilledButtonThemeData(style: primaryButtonStyle),
    inputDecorationTheme: const InputDecorationTheme(
      errorStyle: TextStyle(color: errorColor),
    ),
  );
}
