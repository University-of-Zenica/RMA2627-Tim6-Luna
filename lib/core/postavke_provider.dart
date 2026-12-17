import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum LunaJezik {
  bosanski('bs', 'Bosanski'),
  engleski('en', 'English');

  final String kod;
  final String naziv;

  const LunaJezik(this.kod, this.naziv);
}

/// Jezik, veličina teksta i visoki kontrast. Izbor se pamti lokalno.
class PostavkeProvider extends ChangeNotifier {
  static const _kljucJezik = 'jezik';
  static const _kljucFont = 'velicina_fonta';
  static const _kljucKontrast = 'visoki_kontrast';

  /// Dostupni faktori veličine teksta: mali, normalan, veliki, najveći.
  static const List<double> velicineFonta = [0.85, 1.0, 1.15, 1.3];

  LunaJezik _jezik = LunaJezik.bosanski;
  double _velicinaFonta = 1.0;
  bool _visokiKontrast = false;

  LunaJezik get jezik => _jezik;
  double get velicinaFonta => _velicinaFonta;
  bool get visokiKontrast => _visokiKontrast;

  /// Učitava sačuvane postavke pri pokretanju aplikacije.
  Future<void> ucitajPostavke() async {
    final prefs = await SharedPreferences.getInstance();

    final indeksJezika = prefs.getInt(_kljucJezik) ?? 0;
    if (indeksJezika >= 0 && indeksJezika < LunaJezik.values.length) {
      _jezik = LunaJezik.values[indeksJezika];
    }

    final font = prefs.getDouble(_kljucFont) ?? 1.0;
    if (velicineFonta.contains(font)) {
      _velicinaFonta = font;
    }

    _visokiKontrast = prefs.getBool(_kljucKontrast) ?? false;
    notifyListeners();
  }

  Future<void> promijeniJezik(LunaJezik novi) async {
    _jezik = novi;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kljucJezik, novi.index);
  }

  Future<void> promijeniVelicinuFonta(double faktor) async {
    _velicinaFonta = faktor;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_kljucFont, faktor);
  }

  Future<void> promijeniVisokiKontrast(bool ukljucen) async {
    _visokiKontrast = ukljucen;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kljucKontrast, ukljucen);
  }
}