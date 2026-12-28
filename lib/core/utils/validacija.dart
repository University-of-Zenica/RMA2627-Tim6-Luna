/// Provjere unosa za forme. Vraćaju poruku greške ili null ako je sve u redu.
class Validacija {
  Validacija._();

  static final _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static String? ime(String? vrijednost) {
    if (vrijednost == null || vrijednost.trim().length < 2) {
      return 'Ime mora imati bar 2 znaka.';
    }
    return null;
  }

  static String? email(String? vrijednost) {
    if (vrijednost == null || !_emailRegex.hasMatch(vrijednost.trim())) {
      return 'Unesi ispravan email.';
    }
    return null;
  }

  static String? lozinka(String? vrijednost) {
    if (vrijednost == null || vrijednost.length < 6) {
      return 'Lozinka mora imati bar 6 znakova.';
    }
    return null;
  }
}