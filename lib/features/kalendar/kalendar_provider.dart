import 'package:flutter/foundation.dart';
import '../../core/utils/datum_pomocnik.dart';
import '../../data/modeli/ciklus.dart';
import '../../data/repozitoriji/ciklus_repozitorij.dart';

/// Drži listu ciklusa i pravila za upis početka i kraja menstruacije.
class KalendarProvider extends ChangeNotifier {
  final CiklusRepozitorij _repozitorij;

  KalendarProvider(this._repozitorij);

  List<Ciklus> _ciklusi = [];

  List<Ciklus> get ciklusi => _ciklusi;

  /// Ciklus koji još nema kraj, ili null ako ga nema.
  Ciklus? get ciklusUToku {
    for (final ciklus in _ciklusi) {
      if (ciklus.jeUToku) return ciklus;
    }
    return null;
  }

  bool get imaCiklusUToku => ciklusUToku != null;

  Future<void> ucitaj() async {
    _ciklusi = await _repozitorij.dohvatiCikluse();
    notifyListeners();
  }

  /// Da li je taj dan unutar neke menstruacije (uključujući prvi i zadnji dan).
  bool jeDanMenstruacije(DateTime dan) {
    final d = DatumPomocnik.samoDatum(dan);
    final danas = DatumPomocnik.samoDatum(DateTime.now());
    for (final ciklus in _ciklusi) {
      // Ako menstruacija traje, računamo je do danas.
      final kraj = ciklus.kraj ?? danas;
      if (!d.isBefore(ciklus.pocetak) && !d.isAfter(kraj)) return true;
    }
    return false;
  }

  /// Vraća tekst greške ili null ako je sve uspjelo.
  Future<String?> zabiljeziPocetak(DateTime dan) async {
    final d = DatumPomocnik.samoDatum(dan);
    final danas = DatumPomocnik.samoDatum(DateTime.now());

    if (d.isAfter(danas)) {
      return 'Početak menstruacije ne može biti u budućnosti.';
    }
    if (imaCiklusUToku) {
      return 'Prvo označi kraj trenutne menstruacije.';
    }
    if (jeDanMenstruacije(d)) {
      return 'Taj dan je već unutar zabilježene menstruacije.';
    }

    await _repozitorij.dodajCiklus(Ciklus(pocetak: d));
    await ucitaj();
    return null;
  }

  /// Vraća tekst greške ili null ako je sve uspjelo.
  Future<String?> zabiljeziKraj(DateTime dan) async {
    final d = DatumPomocnik.samoDatum(dan);
    final danas = DatumPomocnik.samoDatum(DateTime.now());
    final ciklus = ciklusUToku;

    if (ciklus == null) return 'Nema menstruacije u toku.';
    if (d.isBefore(ciklus.pocetak)) {
      return 'Kraj menstruacije ne može biti prije početka.';
    }
    if (d.isAfter(danas)) {
      return 'Kraj menstruacije ne može biti u budućnosti.';
    }

    await _repozitorij.azurirajCiklus(ciklus.sKrajem(d));
    await ucitaj();
    return null;
  }

  Future<void> obrisiCiklus(int id) async {
    await _repozitorij.obrisiCiklus(id);
    await ucitaj();
  }
}