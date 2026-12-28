import 'package:flutter/material.dart';

/// Visoki kontrast: crni/bijeli tekst i tamnija (ili svjetlija) primarna boja.
class Pristupacnost {
  Pristupacnost._();

  static ThemeData primijeni(ThemeData tema, bool visokiKontrast) {
    if (!visokiKontrast) return tema;

    final tamna = tema.brightness == Brightness.dark;
    final tekst = tamna ? Colors.white : Colors.black;
    final pozadina = tamna ? Colors.black : Colors.white;

    final hsl = HSLColor.fromColor(tema.colorScheme.primary);
    final primarna = hsl.withLightness(tamna ? 0.78 : 0.28).toColor();

    final sema = tema.colorScheme.copyWith(
      primary: primarna,
      onPrimary: tamna ? Colors.black : Colors.white,
      onSurface: tekst,
      onSurfaceVariant: tekst,
      surface: pozadina,
      outline: tekst,
      outlineVariant: tekst.withAlpha(160),
    );

    return tema.copyWith(
      colorScheme: sema,
      scaffoldBackgroundColor: pozadina,
      textTheme: tema.textTheme.apply(bodyColor: tekst, displayColor: tekst),
    );
  }
}