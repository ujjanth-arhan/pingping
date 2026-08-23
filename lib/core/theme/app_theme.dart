import 'package:flutter/material.dart';

enum ThemePreset { violet, ocean, forest, sunset, rose }

extension ThemePresetDetails on ThemePreset {
  String get label => switch (this) {
    ThemePreset.violet => 'Violet',
    ThemePreset.ocean => 'Ocean',
    ThemePreset.forest => 'Forest',
    ThemePreset.sunset => 'Sunset',
    ThemePreset.rose => 'Rose',
  };

  Color get seedColor => switch (this) {
    ThemePreset.violet => const Color(0xFF6750A4),
    ThemePreset.ocean => const Color(0xFF006A6A),
    ThemePreset.forest => const Color(0xFF386A20),
    ThemePreset.sunset => const Color(0xFF9C432E),
    ThemePreset.rose => const Color(0xFF984061),
  };
}

abstract final class AppTheme {
  static ThemeData light(ThemePreset preset) {
    return _build(Brightness.light, preset.seedColor);
  }

  static ThemeData dark(ThemePreset preset) {
    return _build(Brightness.dark, preset.seedColor);
  }

  static ThemeData _build(Brightness brightness, Color seedColor) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      cardTheme: CardThemeData(
        elevation: 0,
        color: colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
