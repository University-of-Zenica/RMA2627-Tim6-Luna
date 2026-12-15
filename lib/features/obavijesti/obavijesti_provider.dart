import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  }

  Future<void> postaviPodsjetnikCiklus(bool vrijednost) async {
    _podsjetnikCiklus = vrijednost;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kljucPodsjetnikCiklus, vrijednost);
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
  }

  Future<void> postaviOvulaciju(bool vrijednost) async {
    _ovulacija = vrijednost;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kljucOvulacija, vrijednost);
  }

  Future<void> postaviDnevneSimptome(bool vrijednost) async {
    _dnevniSimptomi = vrijednost;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kljucDnevniSimptomi, vrijednost);
  }

  Future<void> postaviVrijemePodsjetnika(TimeOfDay novoVrijeme) async {
    _vrijemePodsjetnika = novoVrijeme;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kljucSatPodsjetnika, novoVrijeme.hour);
    await prefs.setInt(_kljucMinutaPodsjetnika, novoVrijeme.minute);
  }
}