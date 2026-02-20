import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';

import '../../core/constants/app_constants.dart';

/// ═══════════════════════════════════════════════
/// Theme Cubit — Dark/Light mode toggle
/// Hive এ persist হয় যাতে app restart এ মনে থাকে
/// ═══════════════════════════════════════════════
class ThemeCubit extends Cubit<ThemeMode> {
  final Box _settingsBox;

  ThemeCubit(this._settingsBox)
      : super(
    _settingsBox.get(SettingsKeys.isDarkMode, defaultValue: false)
        ? ThemeMode.dark
        : ThemeMode.light,
  );

  bool get isDark => state == ThemeMode.dark;

  void toggleTheme() {
    final newMode = isDark ? ThemeMode.light : ThemeMode.dark;
    _settingsBox.put(SettingsKeys.isDarkMode, !isDark);
    emit(newMode);
  }
}