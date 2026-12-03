import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'tema_app.dart';

// Guarda y expone el modo de tema (oscuro por defecto).
class ThemeProvider extends ChangeNotifier {
  ThemeProvider() {
    _loadTheme();
  }

  static const _clave = 'isDarkMode';

  bool _isDarkMode = true;
  bool get isDarkMode => _isDarkMode;

  final ThemeData lightTheme = construirTema(Brightness.light);
  final ThemeData darkTheme = construirTema(Brightness.dark);

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool(_clave) ?? true;
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_clave, _isDarkMode);
  }
}
