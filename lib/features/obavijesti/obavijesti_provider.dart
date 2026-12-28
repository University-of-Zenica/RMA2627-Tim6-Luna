import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/obavijesti_servis.dart';

/// Upravlja postavkama podsjetnika i obavijesti u aplikaciji Luna.
class ObavijestiProvider extends ChangeNotifier {
  static const _kljucPodsjetnikCiklus = 'obavijesti_ciklus';
  static const _kljucDaniUnaprijed = 'obavijesti_dani_unaprijed';
  static const _kljucPlodniDani = 'obavijesti_plodni_dani';
  static const _kljucOvulacija = 'obavijesti_ovulacija';
  static const _kljucDnevniSimptomi = 'obavijesti_dnevni_simptomi';
  static const _kljucSatPodsjetnika = 'obavijesti_sat';
  static const _kljucMinutaPodsjetnika = 'obavijesti_minuta';

  bool _podsjetnikCiklus = true;
  int _daniUnaprijed = 2;
  bool _plodniDani = true;
  bool _ovulacija = true;
  bool _dnevniSimptomi = false;
  TimeOfDay _vrijemePodsjetnika = const TimeOfDay(hour: 20, minute: 0);

  bool get podsjetnikCiklus => _podsjetnikCiklus;
  int get daniUnaprijed => _daniUnaprijed;
  bool get plodniDani => _plodniDani;
  bool get ovulacija => _ovulacija;
  bool get dnevniSimptomi => _dnevniSimptomi;
  TimeOfDay get vrijemePodsjetnika => _vrijemePodsjetnika;

  String get formatiranoVrijeme {
    final sati = _vrijemePodsjetnika.hour.toString().padLeft(2, '0');
    final minute = _vrijemePodsjetnika.minute.toString().padLeft(2, '0');
    return '$sati:$minute';
  }

  DateTime _sljedeciTerminZaVrijeme(TimeOfDay vrijeme) {
    final sada = DateTime.now();
    var termin = DateTime(
      sada.year,
      sada.month,
      sada.day,
      vrijeme.hour,
      vrijeme.minute,
    );
    if (termin.isBefore(sada)) {
      termin = termin.add(const Duration(days: 1));
    }
    return termin;
  }

  /// Učitava sačuvane postavke obavijesti iz lokalne memorije.
  Future<void> ucitajPostavke() async {
    final prefs = await SharedPreferences.getInstance();
    _podsjetnikCiklus = prefs.getBool(_kljucPodsjetnikCiklus) ?? true;
    _daniUnaprijed = prefs.getInt(_kljucDaniUnaprijed) ?? 2;
    _plodniDani = prefs.getBool(_kljucPlodniDani) ?? true;
    _ovulacija = prefs.getBool(_kljucOvulacija) ?? true;
    _dnevniSimptomi = prefs.getBool(_kljucDnevniSimptomi) ?? false;

    final sat = prefs.getInt(_kljucSatPodsjetnika) ?? 20;
    final minuta = prefs.getInt(_kljucMinutaPodsjetnika) ?? 0;
    _vrijemePodsjetnika = TimeOfDay(hour: sat, minute: minuta);

    notifyListeners();
    await osvjeziDnevniPodsjetnik();
  }

  Future<void> osvjeziDnevniPodsjetnik() async {
    final servis = ObavijestiServis.instanca;
    if (_dnevniSimptomi) {
      await servis.zatraziDozvolu();
      await servis.zakazi(
        id: ObavijestiServis.idDnevniUnos,
        naslov: 'Luna — Dnevni podsjetnik',
        tijelo: 'Zabilježi današnje simptome i raspoloženje.',
        datumVrijeme: _sljedeciTerminZaVrijeme(_vrijemePodsjetnika),
        ponavljanje: DateTimeComponents.time,
      );
    } else {
      await servis.otkazi(ObavijestiServis.idDnevniUnos);
    }
  }

  /// Osvježava zakazivanje za menstruaciju, plodne dane i ovulaciju.
  Future<void> osvjeziZakazivanjeCiklusa({
    DateTime? sljedecaMenstruacija,
    DateTime? datumOvulacije,
  }) async {
    final servis = ObavijestiServis.instanca;

    if (_podsjetnikCiklus && sljedecaMenstruacija != null) {
      final datum = sljedecaMenstruacija.subtract(Duration(days: _daniUnaprijed));
      final termin = DateTime(
        datum.year,
        datum.month,
        datum.day,
        _vrijemePodsjetnika.hour,
        _vrijemePodsjetnika.minute,
      );
      await servis.zakazi(
        id: ObavijestiServis.idMenstruacija,
        naslov: 'Luna — Početak menstruacije',
        tijelo: 'Očekivani početak ciklusa je za $_daniUnaprijed dana.',
        datumVrijeme: termin,
      );
    } else if (!_podsjetnikCiklus) {
      await servis.otkazi(ObavijestiServis.idMenstruacija);
    }

    if (_plodniDani && datumOvulacije != null) {
      final datum = datumOvulacije.subtract(const Duration(days: 5));
      final termin = DateTime(
        datum.year,
        datum.month,
        datum.day,
        _vrijemePodsjetnika.hour,
        _vrijemePodsjetnika.minute,
      );
      await servis.zakazi(
        id: ObavijestiServis.idPlodniDani,
        naslov: 'Luna — Plodni dani',
        tijelo: 'Počinje procijenjeni plodni prozor.',
        datumVrijeme: termin,
      );
    } else if (!_plodniDani) {
      await servis.otkazi(ObavijestiServis.idPlodniDani);
    }

    if (_ovulacija && datumOvulacije != null) {
      final termin = DateTime(
        datumOvulacije.year,
        datumOvulacije.month,
        datumOvulacije.day,
        _vrijemePodsjetnika.hour,
        _vrijemePodsjetnika.minute,
      );
      await servis.zakazi(
        id: 1004,
        naslov: 'Luna — Dan ovulacije',
        tijelo: 'Danas je procijenjeni dan ovulacije.',
        datumVrijeme: termin,
      );
    } else if (!_ovulacija) {
      await servis.otkazi(1004);
    }
  }

  Future<void> posaljiProbnuObavijest() async {
    await ObavijestiServis.instanca.posaljiProbnu(
      naslov: 'Luna — Probna obavijest',
      tijelo: 'Notifikacije rade ispravno!',
    );
  }

  Future<void> postaviPodsjetnikCiklus(bool vrijednost) async {
    _podsjetnikCiklus = vrijednost;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kljucPodsjetnikCiklus, vrijednost);
    if (vrijednost) {
      await ObavijestiServis.instanca.zatraziDozvolu();
    } else {
      await ObavijestiServis.instanca.otkazi(ObavijestiServis.idMenstruacija);
    }
  }

  Future<void> postaviDaneUnaprijed(int dani) async {
    _daniUnaprijed = dani;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kljucDaniUnaprijed, dani);
  }

  Future<void> postaviPlodneDane(bool vrijednost) async {
    _plodniDani = vrijednost;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kljucPlodniDani, vrijednost);
    if (vrijednost) {
      await ObavijestiServis.instanca.zatraziDozvolu();
    } else {
      await ObavijestiServis.instanca.otkazi(ObavijestiServis.idPlodniDani);
    }
  }

  Future<void> postaviOvulaciju(bool vrijednost) async {
    _ovulacija = vrijednost;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kljucOvulacija, vrijednost);
    if (vrijednost) {
      await ObavijestiServis.instanca.zatraziDozvolu();
    } else {
      await ObavijestiServis.instanca.otkazi(1004);
    }
  }

  Future<void> postaviDnevneSimptome(bool vrijednost) async {
    _dnevniSimptomi = vrijednost;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kljucDnevniSimptomi, vrijednost);
    await osvjeziDnevniPodsjetnik();
  }

  Future<void> postaviVrijemePodsjetnika(TimeOfDay novoVrijeme) async {
    _vrijemePodsjetnika = novoVrijeme;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kljucSatPodsjetnika, novoVrijeme.hour);
    await prefs.setInt(_kljucMinutaPodsjetnika, novoVrijeme.minute);
    await osvjeziDnevniPodsjetnik();
  }
}