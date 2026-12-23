import 'package:flutter/foundation.dart';
import '../../core/utils/datum_pomocnik.dart';
import '../../core/utils/temperatura_validacija.dart';
import '../../data/modeli/ovulacijski_test.dart';
import '../../data/modeli/temperatura.dart';
import '../../data/repozitoriji/ciklus_repozitorij.dart';

/// Drži temperature i ovulacijske testove, te pravila za njihov unos.
class TemperaturaProvider extends ChangeNotifier {
  static const int danaNaGrafu = 30;

  final CiklusRepozitorij _repozitorij;
  final DateTime datum; // dan za koji unosimo

  TemperaturaProvider(this._repozitorij, DateTime datum)
      : datum = DatumPomocnik.samoDatum(datum);

  List<Temperatura> _temperature = []; // od najstarije prema najnovijoj
  List<OvulacijskiTest> _testovi = []; // od najnovijeg prema najstarijem
  bool _ucitava = true;

  List<OvulacijskiTest> get testovi => _testovi;
  bool get ucitava => _ucitava;

  /// Prvi dan prozora koji prikazujemo na grafu (danas - 29 dana).
  DateTime get pocetakProzora => DatumPomocnik.dodajDane(
        DatumPomocnik.samoDatum(DateTime.now()),
        -(danaNaGrafu - 1),
      );

  /// Temperature unutar prozora grafa, od najstarije prema najnovijoj.
  List<Temperatura> get temperatureZaGraf => _temperature
      .where((t) => !t.datum.isBefore(pocetakProzora))
      .toList();

  /// Zadnjih 10 mjerenja, najnovije prvo.
  List<Temperatura> get zadnjeTemperature =>
      _temperature.reversed.take(10).toList();

  /// Mjerenje za odabrani dan, ili null.
  Temperatura? get temperaturaZaDatum {
    for (final t in _temperature) {
      if (DatumPomocnik.razlikaUDanima(t.datum, datum) == 0) return t;
    }
    return null;
  }

  Future<void> ucitaj() async {
    _temperature = await _repozitorij.dohvatiTemperature();
    _testovi = await _repozitorij.dohvatiOvulacijskeTestove();
    _ucitava = false;
    notifyListeners();
  }

  bool get _jeBuduciDan =>
      datum.isAfter(DatumPomocnik.samoDatum(DateTime.now()));

  /// Vraća tekst greške ili null ako je sve uspjelo.
  Future<String?> spremiTemperaturu(String tekst) async {
    final greska = TemperaturaValidacija.provjeri(tekst);
    if (greska != null) return greska;
    if (_jeBuduciDan) return 'Ne možeš unijeti temperaturu za budući dan.';

    final vrijednost = TemperaturaValidacija.parsiraj(tekst)!;
    await _repozitorij.spremiTemperaturu(Temperatura(
      id: temperaturaZaDatum?.id,
      datum: datum,
      vrijednost: (vrijednost * 100).round() / 100, // dvije decimale
    ));
    await ucitaj();
    return null;
  }

  Future<void> obrisiTemperaturu(Temperatura temperatura) async {
    await _repozitorij.obrisiTemperaturu(temperatura.id!);
    await ucitaj();
  }

  /// Vraća tekst greške ili null ako je sve uspjelo.
  Future<String?> dodajTest(String rezultat) async {
    if (_jeBuduciDan) return 'Ne možeš unijeti test za budući dan.';
    await _repozitorij.dodajOvulacijskiTest(
      OvulacijskiTest(datum: datum, rezultat: rezultat),
    );
    await ucitaj();
    return null;
  }

  Future<void> obrisiTest(OvulacijskiTest test) async {
    await _repozitorij.obrisiOvulacijskiTest(test.id!);
    await ucitaj();
  }
}