import 'package:material_ui/material_ui.dart';

/// Murevet tasarım token'ları. Marka (logo B, 2026-11-28): lacivert + altın,
/// kırmızı yalnızca yazı logosundaki "EVET" vurgusunda.
class MurevetColors {
  static const ivory = Color(0xFFFBF7F2);
  static const ink = Color(0xFF1B2A4A);
  static const navy = Color(0xFF13213F);
  static const gold = Color(0xFFC9A24B);
  static const evet = Color(0xFFC0392B);
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: MurevetColors.navy,
    primary: MurevetColors.navy,
    secondary: MurevetColors.gold,
    surface: MurevetColors.ivory,
    onSurface: MurevetColors.ink,
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: MurevetColors.ivory,
    inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
    ),
  );
}
