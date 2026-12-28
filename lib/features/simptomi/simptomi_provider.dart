import 'package:flutter/foundation.dart';
import '../../core/utils/datum_pomocnik.dart';
import '../../data/modeli/dnevni_unos.dart';
import '../../data/repozitoriji/ciklus_repozitorij.dart';

/// Drži stanje forme za unos simptoma jednog dana i sprema ga u bazu.
class SimptomiProvider extends ChangeNotifier {
  static const List<String> raspolozenja = [
    'Sretna',
    'Mirna',
    'Tužna',
    'Razdražljiva',
    'Anksiozna',
  ];

  final CiklusRepozitorij _repozitorij;
  final DateTime datum;

  SimptomiProvider(this._repozitorij, DateTime datum)
      : datum = DatumPomocnik.samoDatum(datum);

  int? _id; // id postojećeg unosa, null ako je novi
  double _bol = 0;
  double _grcevi = 0;
  double _pms = 0;
  double _energija = 0;
  double _san = 0;
  String? _raspolozenje;
  String _biljeska = '';
  bool _ucitava = true;
  bool _sprema = false;

  double get bol => _bol;
  double get grcevi => _grcevi;
  double get pms => _pms;
  double get energija => _energija;
  double get san => _san;
  String? get raspolozenje => _raspolozenje;
  String get biljeska => _biljeska;
  bool get ucitava => _ucitava;
  bool get sprema => _sprema;
  bool get jeIzmjena => _id != null;

  /// Popunjava formu postojećim unosom za taj dan (ako ga ima).
  Future<void> ucitaj() async {
    final unos = await _repozitorij.dohvatiDnevniUnos(datum);
    if (unos != null) {
      _id = unos.id;
      _bol = (unos.bol ?? 0).toDouble();
      _grcevi = (unos.grcevi ?? 0).toDouble();
      _pms = (unos.pms ?? 0).toDouble();
      _energija = (unos.energija ?? 0).toDouble();
      _san = unos.san ?? 0;
      _raspolozenje = unos.raspolozenje;
      _biljeska = unos.biljeska ?? '';
    }
    _ucitava = false;
    notifyListeners();
  }

  void postaviBol(double v) {
    _bol = v;
    notifyListeners();
  }

  void postaviGrceve(double v) {
    _grcevi = v;
    notifyListeners();
  }

  void postaviPms(double v) {
    _pms = v;
    notifyListeners();
  }

  void postaviEnergiju(double v) {
    _energija = v;
    notifyListeners();
  }

  void postaviSan(double v) {
    _san = v;
    notifyListeners();
  }

  /// Ponovni klik na isto raspoloženje ga poništava.
  void postaviRaspolozenje(String? v) {
    _raspolozenje = (_raspolozenje == v) ? null : v;
    notifyListeners();
  }

  /// Bilješka se ne poziva notifyListeners, jer je TextField sam drži.
  void postaviBiljesku(String v) => _biljeska = v;

  Future<void> spremi() async {
    _sprema = true;
    notifyListeners();

    final biljeska = _biljeska.trim();
    final unos = DnevniUnos(
      id: _id,
      datum: datum,
      bol: _bol.round(),
      grcevi: _grcevi.round(),
      pms: _pms.round(),
      raspolozenje: _raspolozenje,
      energija: _energija.round(),
      san: _san,
      biljeska: biljeska.isEmpty ? null : biljeska,
    );
    await _repozitorij.spremiDnevniUnos(unos);

    _sprema = false;
    notifyListeners();
  }
}