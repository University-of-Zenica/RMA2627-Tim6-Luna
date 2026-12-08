import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'luna_tema.dart';

/// Upravlja svijetlom/tamnom temom i izborom palete te ih čuva lokalno.
class ThemeProvider extends ChangeNotifier {
  static const _kljucTamnaTema = 'tamna_tema';
  static const _kljucPaleta = 'odabrana_paleta';

  ThemeMode _rezimTeme = ThemeMode.light;
  LunaPaleta _paleta = LunaPaleta.ruza;

  ThemeMode get rezimTeme => _rezimTeme;
  LunaPaleta get paleta => _paleta;
  bool get jeTamna => _rezimTeme == ThemeMode.dark;

  ThemeData get svijetlaTema => LunaTema.svijetla(_paleta);
  ThemeData get tamnaTema => LunaTema.tamna(_paleta);

  /// Učitava sačuvane postavke teme iz SharedPreferences pri pokretanju.
  Future<void> ucitajPostavke() async {
    final prefs = await SharedPreferences.getInstance();
    final tamna = prefs.getBool(_kljucTamnaTema) ?? false;
    final indeksPalete = prefs.getInt(_kljucPaleta) ?? 0;

    _rezimTeme = tamna ? ThemeMode.dark : ThemeMode.light;
    if (indeksPalete >= 0 && indeksPalete < LunaPaleta.values.length) {
      _paleta = LunaPaleta.values[indeksPalete];
    }
    notifyListeners();
  }

  /// Prebacuje između svijetle i tamne teme i pamti izbor.
  Future<void> promijeniRezimTeme(bool tamna) async {
    _rezimTeme = tamna ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kljucTamnaTema, tamna);
  }

  /// Mijenja paletu boja aplikacije i pamti izbor.
  Future<void> promijeniPaletu(LunaPaleta novaPaleta) async {
    _paleta = novaPaleta;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kljucPaleta, novaPaleta.index);
  }
}