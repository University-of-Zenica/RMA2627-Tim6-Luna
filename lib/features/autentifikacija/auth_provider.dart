import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/api/api_klijent.dart';
import '../../data/modeli/korisnik.dart';

/// Stanje prijave: ko je prijavljen i njegov JWT token (čuva se šifrovano).
class AuthProvider extends ChangeNotifier {
  static const _kljucToken = 'luna_token';
  static const _kljucKorisnik = 'luna_korisnik';

  final ApiKlijent api;
  final FlutterSecureStorage _skladiste;

  AuthProvider({ApiKlijent? api, FlutterSecureStorage? skladiste})
      : api = api ?? ApiKlijent(),
        _skladiste = skladiste ?? const FlutterSecureStorage();

  String? _token;
  Korisnik? _korisnik;
  bool _ucitava = false;

  String? get token => _token;
  Korisnik? get korisnik => _korisnik;
  bool get ucitava => _ucitava;
  bool get jePrijavljen => _token != null && _korisnik != null;

  /// Poziva se pri pokretanju aplikacije: vraća sačuvanu prijavu.
  Future<void> ucitajSesiju() async {
    final token = await _skladiste.read(key: _kljucToken);
    final korisnikJson = await _skladiste.read(key: _kljucKorisnik);

    if (token != null && korisnikJson != null) {
      try {
        _korisnik =
            Korisnik.izJsona(jsonDecode(korisnikJson) as Map<String, dynamic>);
        _token = token;
      } catch (_) {
        await _obrisiSesiju();
      }
    }
    notifyListeners();
  }

  Future<void> prijavi(String email, String lozinka) async {
    _postaviUcitava(true);
    try {
      final odgovor = await api.post('/api/auth/prijava', {
        'email': email,
        'lozinka': lozinka,
      });
      final korisnik =
          Korisnik.izJsona(odgovor['korisnik'] as Map<String, dynamic>);
      final token = odgovor['token'] as String;

      await _skladiste.write(key: _kljucToken, value: token);
      await _skladiste.write(
        key: _kljucKorisnik,
        value: jsonEncode(korisnik.uJson()),
      );
      _token = token;
      _korisnik = korisnik;
    } finally {
      _postaviUcitava(false);
    }
  }

  Future<void> registruj(String ime, String email, String lozinka) async {
    _postaviUcitava(true);
    try {
      await api.post('/api/auth/registracija', {
        'ime': ime,
        'email': email,
        'lozinka': lozinka,
      });
    } finally {
      _postaviUcitava(false);
    }
    await prijavi(email, lozinka);
  }

  Future<void> odjavi() async {
    await _obrisiSesiju();
    notifyListeners();
  }

  Future<void> _obrisiSesiju() async {
    await _skladiste.delete(key: _kljucToken);
    await _skladiste.delete(key: _kljucKorisnik);
    _token = null;
    _korisnik = null;
  }

  void _postaviUcitava(bool vrijednost) {
    _ucitava = vrijednost;
    notifyListeners();
  }
}