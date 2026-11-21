import 'package:flutter/material.dart';

abstract final class O {
  static const bg = Color(0xFFF2F6F1);
  static const ink = Color(0xFF12261A);
  static const muted = Color(0xFF55665B);
  static const muted2 = Color(0xFF47574D);
  static const chipInk = Color(0xFF3B4A40);
  static const primary = Color(0xFF0E5B2E);
  static const action = Color(0xFF1F7A33);
  static const lime = Color(0xFF8BE07F);
  static const onHero1 = Color(0xFFD4F0CF);
  static const onHero2 = Color(0xFFB9E6B2);
  static const onHero3 = Color(0xFFC9EDC3);
  static const okDot = Color(0xFF2FB344);
  static const okSoft = Color(0xFFDDF3D8);
  static const iconSoft = Color(0xFFE6F4E3);
  static const neutralSoft = Color(0xFFEDF0EC);
  static const offDot = Color(0xFF9AA79F);
  static const border = Color(0xFFE1E8E0);
  static const border2 = Color(0xFFDCE5DA);
  static const divider = Color(0xFFEDF1EC);
  static const track = Color(0xFFEDF2EC);
  static const trackAlt = Color(0xFFE4EBE3);
  static const outlineBtn = Color(0xFFCBD6C9);
  static const blue = Color(0xFF1D63C9);
  static const blueSoft = Color(0xFFE3EEFC);
  static const blueChip = Color(0xFF1D55AD);
  static const purple = Color(0xFF6D3FD1);
  static const purpleSoft = Color(0xFFEFE9FC);
  static const purpleChip = Color(0xFF5B32B8);
  static const purpleBlock = Color(0xFFC9B8F2);
  static const orange = Color(0xFFC2410C);
  static const pubSoft = Color(0xFFFDEBDD);
  static const pubInk = Color(0xFFA3370A);
  static const shadow = BoxShadow(color: Color(0x2912261A), offset: Offset(0, 1), blurRadius: 3);
}

TextStyle grotesk(double size, {FontWeight weight = FontWeight.w600, double letterSpacing = 0, Color? color}) =>
    TextStyle(fontFamily: 'SpaceGrotesk', fontSize: size, fontWeight: weight, letterSpacing: letterSpacing, color: color);

TextStyle inter(double size, {FontWeight weight = FontWeight.w400, Color? color}) =>
    TextStyle(fontFamily: 'Inter', fontSize: size, fontWeight: weight, color: color);

TextStyle mono(double size, {Color? color}) =>
    TextStyle(fontFamily: 'JetBrainsMono', fontSize: size, fontWeight: FontWeight.w500, color: color);

ThemeData originalTheme() => ThemeData(
      useMaterial3: true,
      fontFamily: 'Inter',
      visualDensity: VisualDensity.standard, // the artboards' density on every target (010 FR-1.b)
      scaffoldBackgroundColor: O.bg,
      colorScheme: ColorScheme.fromSeed(seedColor: O.primary, primary: O.primary, surface: O.bg),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        height: 78,
        indicatorColor: O.okSoft,
        labelTextStyle: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected)
            ? inter(11, weight: FontWeight.w700, color: O.primary)
            : inter(11, weight: FontWeight.w500, color: O.muted)),
        iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
            size: 20, color: s.contains(WidgetState.selected) ? O.primary : O.muted)),
      ),
      navigationRailTheme: NavigationRailThemeData( // 010 FR-2.c: the bottom bar's look, on its side
        backgroundColor: Colors.white,
        minWidth: 80, // the 1 px border line is drawn over its right edge (010 D7)
        labelType: NavigationRailLabelType.all,
        indicatorColor: O.okSoft,
        selectedLabelTextStyle: inter(11, weight: FontWeight.w700, color: O.primary),
        unselectedLabelTextStyle: inter(11, weight: FontWeight.w500, color: O.muted),
        selectedIconTheme: const IconThemeData(size: 20, color: O.primary),
        unselectedIconTheme: const IconThemeData(size: 20, color: O.muted),
      ),
      // 010 FR-5.a: Material buttons point only on the web (adaptiveClickable); the hand on every target.
      textButtonTheme: const TextButtonThemeData(style: ButtonStyle(mouseCursor: WidgetStateMouseCursor.clickable)),
      filledButtonTheme: const FilledButtonThemeData(style: ButtonStyle(mouseCursor: WidgetStateMouseCursor.clickable)),
      outlinedButtonTheme: const OutlinedButtonThemeData(style: ButtonStyle(mouseCursor: WidgetStateMouseCursor.clickable)),
      sliderTheme: const SliderThemeData(
        activeTrackColor: O.action,
        thumbColor: O.action,
        inactiveTrackColor: O.border,
      ),
    );

// 001 FR-4.d, FR-4.e as written at the tag: the original look's missing value and weekdays.
const oDash = '—';

String oDec1(num? v) => v == null ? oDash : v.toStringAsFixed(1);

String oWeekday(DateTime d) => const ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'][d.weekday - 1];

// 004 FR-1.c, FR-1.g as written at the tag.
String oGateText(bool? open) => open == null ? oDash : (open ? 'Abierta' : 'Cerrada');

String oAngleText(int? a) => a == null ? oDash : '$a°';
