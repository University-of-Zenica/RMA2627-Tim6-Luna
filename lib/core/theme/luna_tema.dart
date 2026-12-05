import 'package:flutter/material.dart';
import 'luna_boje.dart';

/// Tema aplikacije. Hana na ovome gradi prebacivanje svijetla/tamna tema.
class LunaTema {
  LunaTema._();

  static ThemeData svijetla() {
    final sema = ColorScheme.fromSeed(
      seedColor: LunaBoje.ruza,
      brightness: Brightness.light,
    ).copyWith(
      primary: LunaBoje.ruza,
      secondary: LunaBoje.breskva,
      surface: LunaBoje.pozadina,
      error: LunaBoje.greska,
    );
    return _napravi(sema, LunaBoje.pozadina);
  }

  static ThemeData tamna() {
    final sema = ColorScheme.fromSeed(
      seedColor: LunaBoje.ruza,
      brightness: Brightness.dark,
    ).copyWith(primary: LunaBoje.ruza);
    return _napravi(sema, sema.surface);
  }

  static ThemeData _napravi(ColorScheme sema, Color pozadina) {
    final tekstTema = const TextTheme(
      headlineMedium: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
      titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
      titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      bodyLarge: TextStyle(fontSize: 16),
      bodyMedium: TextStyle(fontSize: 14),
      bodySmall: TextStyle(fontSize: 12),
    ).apply(bodyColor: sema.onSurface, displayColor: sema.onSurface);

    return ThemeData(
      useMaterial3: true,
      colorScheme: sema,
      scaffoldBackgroundColor: pozadina,
      textTheme: tekstTema,
    );
  }
}