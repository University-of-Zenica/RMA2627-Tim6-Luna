import 'package:flutter/foundation.dart';
import '../../core/utils/datum_pomocnik.dart';
import '../../core/utils/predikcija_ciklusa.dart';
import '../../data/modeli/ciklus.dart';
import '../../data/modeli/faza_ciklusa.dart';
import '../../data/repozitoriji/ciklus_repozitorij.dart';
import '../../data/modeli/plodni_prozor.dart';

/// Drži listu ciklusa, pravila za upis i predikciju za prikaz u kalendaru.
class KalendarProvider extends ChangeNotifier {
  final CiklusRepozitorij _repozitorij;
  final int _zadanaDuzinaCiklusa;
  final int _zadanoTrajanjeMenstruacije;

  KalendarProvider(
    this._repozitorij, {
    int zadanaDuzinaCiklusa = PredikcijaCiklusa.zadanaDuzinaCiklusa,
    int zadanoTrajanjeMenstruacije =
        PredikcijaCiklusa.zadanoTrajanjeMenstruacije,
  })  : _zadanaDuzinaCiklusa = zadanaDuzinaCiklusa,
        _zadanoTrajanjeMenstruacije = zadanoTrajanjeMenstruacije;

  List<Ciklus> _ciklusi = [];
  Set<DateTime> _predvidjeniDani = {};
  DateTime? _sljedecaMenstruacija;
  FazaCiklusa? _faza;
  List<PlodniProzor> _plodniProzori = [];
  PlodniProzor? _sljedeciPlodniProzor;

  List<Ciklus> get ciklusi => _ciklusi;
  DateTime? get sljedecaMenstruacija => _sljedecaMenstruacija;
  FazaCiklusa? get faza => _faza;
    PlodniProzor? get sljedeciPlodniProzor => _sljedeciPlodniProzor;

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
    _izracunajPredikciju();
    notifyListeners();
  }

  void _izracunajPredikciju() {
    final danas = DatumPomocnik.samoDatum(DateTime.now());

    _sljedecaMenstruacija = PredikcijaCiklusa.sljedecaMenstruacija(
      _ciklusi,
      zadanaDuzina: _zadanaDuzinaCiklusa,
    );
    _faza = PredikcijaCiklusa.trenutnaFaza(
      _ciklusi,
      zadanaDuzina: _zadanaDuzinaCiklusa,
    );

    // Predviđene dane prikazujemo samo od danas nadalje,
    // i ne preko dana koji su već stvarna menstruacija.
    _predvidjeniDani = PredikcijaCiklusa.predvidjeniDani(
      _ciklusi,
      zadanaDuzina: _zadanaDuzinaCiklusa,
      zadanoTrajanje: _zadanoTrajanjeMenstruacije,
    ).where((dan) => !dan.isBefore(danas) && !jeDanMenstruacije(dan)).toSet();
      _plodniProzori = PredikcijaCiklusa.plodniProzori(
      _ciklusi,
      zadanaDuzina: _zadanaDuzinaCiklusa,
    );
    _sljedeciPlodniProzor = PredikcijaCiklusa.sljedeciPlodniProzor(
      _ciklusi,
      zadanaDuzina: _zadanaDuzinaCiklusa,
    );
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
  /// Da li je taj dan u procijenjenom plodnom prozoru.
  bool jePlodanDan(DateTime dan) =>
      _plodniProzori.any((prozor) => prozor.sadrzi(dan));

  /// Da li je taj dan procijenjeni dan ovulacije.
  bool jeOvulacija(DateTime dan) =>
      _plodniProzori.any((prozor) => prozor.jeOvulacija(dan));
      
  /// Da li je taj dan predviđen kao dan menstruacije.
  bool jePredvidjenDan(DateTime dan) =>
      _predvidjeniDani.contains(DatumPomocnik.samoDatum(dan));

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