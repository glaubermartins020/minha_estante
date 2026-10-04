import 'package:flutter/material.dart';

const _semente = Color(0xFF2F5D62);

ThemeData _montar(Brightness brilho) {
  final esquema = ColorScheme.fromSeed(seedColor: _semente, brightness: brilho);
  return ThemeData(
    useMaterial3: true,
    colorScheme: esquema,
    appBarTheme: AppBarTheme(
      backgroundColor: esquema.surface,
      foregroundColor: esquema.onSurface,
      centerTitle: false,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
    ),
  );
}

ThemeData temaClaro() => _montar(Brightness.light);

ThemeData temaEscuro() => _montar(Brightness.dark);
