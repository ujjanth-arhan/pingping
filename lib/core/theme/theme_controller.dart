import 'package:flutter/material.dart';
import 'package:pingping/core/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends ChangeNotifier {
  ThemeController();

  static const _modeKey = 'theme_mode';
  static const _presetKey = 'theme_preset';

  SharedPreferencesAsync? _preferences;

  SharedPreferencesAsync get _store {
    return _preferences ??= SharedPreferencesAsync();
  }

  ThemeMode _mode = ThemeMode.system;
  ThemePreset _preset = ThemePreset.violet;

  ThemeMode get mode => _mode;
  ThemePreset get preset => _preset;

  Future<void> load() async {
    final savedMode = await _store.getString(_modeKey);
    final savedPreset = await _store.getString(_presetKey);

    _mode = ThemeMode.values.firstWhere(
      (value) => value.name == savedMode,
      orElse: () => ThemeMode.system,
    );
    _preset = ThemePreset.values.firstWhere(
      (value) => value.name == savedPreset,
      orElse: () => ThemePreset.violet,
    );
  }

  Future<void> setMode(ThemeMode mode) async {
    if (_mode == mode) return;
    await _store.setString(_modeKey, mode.name);
    _mode = mode;
    notifyListeners();
  }

  Future<void> setPreset(ThemePreset preset) async {
    if (_preset == preset) return;
    await _store.setString(_presetKey, preset.name);
    _preset = preset;
    notifyListeners();
  }
}
