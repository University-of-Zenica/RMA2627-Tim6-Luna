import 'package:flutter/material.dart';
import 'luna_boje.dart';

/// Dostupne palete boja koje korisnica može odabrati u postavkama.
enum LunaPaleta {
  ruza('Ruža', LunaBoje.ruza),
  lavanda('Lavanda', Color(0xFF9B7EDE)),
  menta('Menta', Color(0xFF52B788));

  final String naziv;
  final Color osnovnaBoja;

  const LunaPaleta(this.naziv, this.osnovnaBoja);
}

/// Tema aplikacije (svijetla i tamna varijanta za odabranu paletu).
class LunaTema {
  LunaTema._();

    static ThemeData svijetla([LunaPaleta paleta = LunaPaleta.ruza]) {
    // Pozadina je vrlo blaga nijansa odabrane palete, a ne fiksna roza.
    final pozadina =
        Color.alphaBlend(paleta.osnovnaBoja.withAlpha(16), Colors.white);

    final sema = ColorScheme.fromSeed(
      seedColor: paleta.osnovnaBoja,
      brightness: Brightness.light,
    ).copyWith(
      primary: paleta.osnovnaBoja,
      secondary: LunaBoje.breskva,
      surface: pozadina,
      error: LunaBoje.greska,
    );
    return _napravi(sema, pozadina);
  }

  static ThemeData tamna([LunaPaleta paleta = LunaPaleta.ruza]) {
    final sema = ColorScheme.fromSeed(
      seedColor: paleta.osnovnaBoja,
      brightness: Brightness.dark,
    ).copyWith(
      primary: paleta.osnovnaBoja,
    );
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