
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppThemeOption {
  blue,
  green,
  red,
}

class ThemeController extends ChangeNotifier {
  static const String _themeKey = 'selected_app_theme';

  AppThemeOption _selectedTheme = AppThemeOption.blue;

  AppThemeOption get selectedTheme => _selectedTheme;

  Color get primaryColor {
    switch (_selectedTheme) {
      case AppThemeOption.blue:
        return const Color(0xFF315CFF);
      case AppThemeOption.green:
        return const Color(0xFF16A34A);
      case AppThemeOption.red:
        return const Color(0xFFDC2626);
    }
  }

  Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();

    final savedTheme = prefs.getString(_themeKey);

    if (savedTheme != null) {
      _selectedTheme = AppThemeOption.values.firstWhere(
            (theme) => theme.name == savedTheme,
        orElse: () => AppThemeOption.blue,
      );
    }

    notifyListeners();
  }

  Future<void> changeTheme(AppThemeOption theme) async {
    _selectedTheme = theme;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, theme.name);

    notifyListeners();
  }
}
