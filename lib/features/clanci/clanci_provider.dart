import 'package:flutter/foundation.dart';
import '../../core/api/api_klijent.dart';
import '../../core/utils/datum_pomocnik.dart';
import 'clanak.dart';
import 'clanci_kes.dart';

/// Članci sa servera (REST). Ako servera nema, koristi se lokalni keš (SQLite).
class ClanciProvider extends ChangeNotifier {
  final ApiKlijent _api;
  final ClanciKes _kes;

  ClanciProvider({ApiKlijent? api, ClanciKes? kes})
      : _api = api ?? ApiKlijent(),
        _kes = kes ?? ClanciKes();

  List<Clanak> _svi = [];
  String _odabranaFaza = 'sve';
  String _jezik = 'bs';
  bool _ucitava = true;
  bool _izKesa = false;

  List<Clanak> get svi => _svi;
  String get odabranaFaza => _odabranaFaza;
  bool get ucitava => _ucitava;
  bool get izKesa => _izKesa;

  List<Clanak> get clanci => _odabranaFaza == 'sve'
      ? _svi
      : _svi.where((clanak) => clanak.faza == _odabranaFaza).toList();

  void postaviFazu(String faza) {
    _odabranaFaza = faza;
    notifyListeners();
  }

  Future<void> ucitaj({String? jezik}) async {
    if (jezik != null) _jezik = jezik;
    _ucitava = true;
    notifyListeners();

    try {
      final odgovor = await _api.get('/api/clanci?lang=$_jezik');
      _svi = (odgovor['clanci'] as List<dynamic>)
          .map((e) => Clanak.fromJson(e as Map<String, dynamic>))
          .toList();
      _izKesa = false;
    } catch (_) {
      try {
        _svi = await _kes.dohvati();
      } catch (_) {
        _svi = [];
      }
      _izKesa = true;
    }

    if (!_izKesa) {
      try {
        await _kes.spremi(_svi);
      } catch (_) {
        // Keš je samo pomoć, pa greška pri spremanju ne smije rušiti prikaz.
      }
    }

    _ucitava = false;
    notifyListeners();
  }

  /// Jedan članak za današnji dan (za karticu "savjet dana" na dashboardu).
  /// Prvo se bira među člancima zadane faze, a ako ih nema, među svima.
  Clanak? savjetDana({String? faza, DateTime? danas}) {
    final izFaze = faza == null
        ? <Clanak>[]
        : _svi.where((clanak) => clanak.faza == faza).toList();
    final izvor = izFaze.isNotEmpty ? izFaze : _svi;
    if (izvor.isEmpty) return null;

    final dan = DatumPomocnik.samoDatum(danas ?? DateTime.now());
    final redniDan =
        DatumPomocnik.razlikaUDanima(DateTime(dan.year, 1, 1), dan);
    return izvor[redniDan % izvor.length];
  }
}