/// Pretvaranje i provjera unosa bazalne temperature.
class TemperaturaValidacija {
  TemperaturaValidacija._();

  static const double min = 35.0;
  static const double max = 38.5;

  /// Prihvata i zarez i tačku ("36,45" ili "36.45"). Vraća null ako nije broj.
  static double? parsiraj(String tekst) {
    final broj = double.tryParse(tekst.trim().replaceAll(',', '.'));
    if (broj == null || !broj.isFinite) return null;
    return broj;
  }

  /// Vraća tekst greške ili null ako je unos ispravan.
  static String? provjeri(String tekst) {
    if (tekst.trim().isEmpty) return 'Unesi temperaturu.';
    final vrijednost = parsiraj(tekst);
    if (vrijednost == null) return 'Unesi broj, npr. 36,45.';
    if (vrijednost < min || vrijednost > max) {
      return 'Temperatura mora biti između 35,0 i 38,5 °C.';
    }
    return null;
  }
}