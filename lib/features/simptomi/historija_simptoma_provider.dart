import 'package:flutter/foundation.dart';
import '../../core/utils/datum_pomocnik.dart';
import '../../data/modeli/dnevni_unos.dart';
import '../../data/repozitoriji/ciklus_repozitorij.dart';

/// Drži odabrani mjesec i listu unosa simptoma za taj mjesec.
class HistorijaSimptomaProvider extends ChangeNotifier {
  final CiklusRepozitorij _repozitorij;

  HistorijaSimptomaProvider(this._repozitorij) {
    final danas = DateTime.now();
    _mjesec = DateTime(danas.year, danas.month);
  }

  late DateTime _mjesec; // uvijek prvi dan mjeseca
  List<DnevniUnos> _unosi = [];
  bool _ucitava = true;

  DateTime get mjesec => _mjesec;
  List<DnevniUnos> get unosi => _unosi;
  bool get ucitava => _ucitava;

  /// Ne dozvoljavamo listanje u budućnost, tamo nema unosa.
  bool get jeTekuciMjesec {
    final danas = DateTime.now();
    return _mjesec.year == danas.year && _mjesec.month == danas.month;
  }

  Future<void> ucitaj() async {
    _ucitava = true;
    notifyListeners();
    _unosi = await _repozitorij.dohvatiDnevneUnoseZaMjesec(_mjesec);
    _ucitava = false;
    notifyListeners();
  }

  Future<void> prethodniMjesec() async {
    _mjesec = DateTime(_mjesec.year, _mjesec.month - 1);
    await ucitaj();
  }

  Future<void> sljedeciMjesec() async {
    if (jeTekuciMjesec) return;
    _mjesec = DateTime(_mjesec.year, _mjesec.month + 1);
    await ucitaj();
  }

  Future<void> obrisi(DnevniUnos unos) async {
    await _repozitorij.obrisiDnevniUnos(unos.id!);
    await ucitaj();
  }
}