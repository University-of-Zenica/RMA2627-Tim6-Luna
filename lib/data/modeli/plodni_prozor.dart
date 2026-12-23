import '../../core/utils/datum_pomocnik.dart';

/// Procijenjeni plodni prozor jednog ciklusa.
class PlodniProzor {
  final DateTime pocetak;
  final DateTime ovulacija;
  final DateTime kraj;

  const PlodniProzor({
    required this.pocetak,
    required this.ovulacija,
    required this.kraj,
  });

  /// Da li dan upada u prozor (uključujući prvi i zadnji dan).
  bool sadrzi(DateTime dan) {
    final d = DatumPomocnik.samoDatum(dan);
    return !d.isBefore(pocetak) && !d.isAfter(kraj);
  }

  bool jeOvulacija(DateTime dan) =>
      DatumPomocnik.razlikaUDanima(DatumPomocnik.samoDatum(dan), ovulacija) ==
      0;
}