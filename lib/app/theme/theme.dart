import 'package:flutter/material.dart';

ThemeData buildCalmiaTheme(Brightness brightness) {
 // Această funcție construiește tema în funcție de luminozitate:Brightness.light, Brightness.dark
  final isDark = brightness == Brightness.dark;
  const calmBlue = Color(0xFF036DA4);
  const calmLight = Color(0xFF5EA3C0);
  const calmSoft = Color(0xFFB9D9DC);
  final background = isDark ? const Color(0xFF0B1F26) : const Color(0xFFE4F4F5);
  final card = isDark ? const Color(0xFF12303A) : const Color(0xFFF5FBFB);
  final foreground = isDark ? const Color(0xFFE7FAFB) : const Color(0xFF143240);

  final scheme =
      ColorScheme.fromSeed(
        brightness: brightness,
        seedColor: calmBlue,
      ).copyWith(
        surface: card,
        primary: isDark ? calmLight : calmBlue,
        secondary: calmLight,
      );
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: background,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: foreground,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: foreground,
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
    ),
    cardTheme: CardThemeData(
      color: card.withValues(alpha: isDark ? 0.95 : 0.88),
      elevation: isDark ? 2 : 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      margin: EdgeInsets.zero,
    ),
    textTheme: ThemeData(
      brightness: brightness,
    ).textTheme.apply(bodyColor: foreground, displayColor: foreground),
    dividerColor: calmSoft.withValues(alpha: isDark ? 0.2 : 0.5),
    iconTheme: IconThemeData(color: foreground),
  );
}
