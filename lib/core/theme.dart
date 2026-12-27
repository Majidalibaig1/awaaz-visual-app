import 'package:material_ui/material_ui.dart';

import 'lang.dart';

/// Mirrored in design/tokens.json for Figma. Change both together.
abstract final class Palette {
  static const paper = Color(0xFFEFF2F7);
  static const ink = Color(0xFF14213D);
  static const card = Color(0xFFFFFFFF);
  static const yes = Color(0xFF1B7F3B);
  static const no = Color(0xFFC21F2B);
  static const sun = Color(0xFFFFC53D);

  static const emergency = Color(0xFFC21F2B);
  static const health = Color(0xFF00756F);
  static const money = Color(0xFF7A4B00);
  static const farming = Color(0xFF2F6B1F);
  static const phone = Color(0xFF1C56B8);
  static const learn = Color(0xFF6A2C91);
}

ThemeData buildTheme(AppLang lang) {
  final urdu = lang == AppLang.ur;
  // Nastaliq letters hang diagonally and need far more line height than Latin.
  TextStyle style(double size, FontWeight weight) =>
      TextStyle(fontSize: size, fontWeight: weight, height: urdu ? 1.7 : 1.25, color: Palette.ink);
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: Palette.phone, surface: Palette.paper),
    scaffoldBackgroundColor: Palette.paper,
    fontFamilyFallback: urdu
        ? const ['Noto Nastaliq Urdu', 'Jameel Noori Nastaleeq', 'Noto Sans Arabic']
        : null,
    textTheme: TextTheme(
      headlineMedium: style(28, FontWeight.w700),
      titleLarge: style(22, FontWeight.w700),
      bodyLarge: style(20, FontWeight.w500),
    ),
  );
}
