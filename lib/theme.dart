import 'package:flutter/material.dart';

abstract final class C {
  static const bg = Color(0xFF07100A);
  static const panel = Color(0xFF0B1610);
  static const navActive = Color(0xFF0C1810);
  static const border = Color(0xFF1E3A25);
  static const border2 = Color(0xFF2E5A39);
  static const text = Color(0xFFD6F5D2);
  static const muted = Color(0xFF7FA68A);
  static const green = Color(0xFF4ADE5A);
  static const amber = Color(0xFFF5B841);
  static const amberDim = Color(0xFF5C4718);
  static const cyan = Color(0xFF5CC8F2);
  static const purple = Color(0xFFB79CFF);
  static const red = Color(0xFFFF8A7A);
}

TextStyle mono(double size, {FontWeight weight = FontWeight.w400, Color color = C.text, double letterSpacing = 0, double? height}) =>
    TextStyle(fontFamily: 'JetBrainsMono', fontSize: size, fontWeight: weight, color: color, letterSpacing: letterSpacing, height: height);

ThemeData appTheme() {
  final base = ThemeData(brightness: Brightness.dark);
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: 'JetBrainsMono',
    scaffoldBackgroundColor: C.bg,
    colorScheme: const ColorScheme.dark(
      primary: C.green,
      onPrimary: C.bg,
      surface: C.bg,
      onSurface: C.text,
      error: C.red,
    ),
    textTheme: base.textTheme.apply(bodyColor: C.text, displayColor: C.text, fontFamily: 'JetBrainsMono'),
    textSelectionTheme: const TextSelectionThemeData(cursorColor: C.green),
    sliderTheme: const SliderThemeData(
      activeTrackColor: C.green,
      thumbColor: C.green,
      inactiveTrackColor: C.border,
    ),
  );
}
