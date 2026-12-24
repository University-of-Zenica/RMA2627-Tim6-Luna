import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/api/api_klijent.dart';

/// Podaci profila. Čuvaju se lokalno, a kad je server dostupan i na serveru (REST).
class ProfilProvider extends ChangeNotifier {
  static const _kljucIme = 'profil_ime';
  static const _kljucEmail = 'profil_email';
  static const _kljucDuzinaCiklusa = 'profil_duzina_ciklusa';
  static const _kljucTrajanjeMenstruacije = 'profil_trajanje_menstruacije';
  static const _kljucKorisnikId = 'profil_korisnik_id';

  final ApiKlijent _api;

  /// Vraća JWT token prijavljenog računa (ili null ako niko nije prijavljen).
  final String? Function()? _dohvatiToken;

  ProfilProvider({ApiKlijent? api, String? Function()? dohvatiToken})
      : _api = api ?? ApiKlijent(),
        _dohvatiToken = dohvatiToken;

  String _ime = 'Korisnica';
  String _email = 'korisnica@luna.ba';
  int _duzinaCiklusa = 28;
  int _trajanjeMenstruacije = 5;

  String get ime => _ime;
  String get email => _email;
  int get duzinaCiklusa => _duzinaCiklusa;
  int get trajanjeMenstruacije => _trajanjeMenstruacije;

  /// Inicijal za avatar krug (npr. 'H' za 'Hana').
  String get inicijal =>
      _ime.trim().isNotEmpty ? _ime.trim()[0].toUpperCase() : 'L';

  /// Učitava sačuvane podatke profila iz lokalne memorije.
  Future<void> ucitajProfil() async {
    final prefs = await SharedPreferences.getInstance();
    _ime = prefs.getString(_kljucIme) ?? 'Korisnica';
    _email = prefs.getString(_kljucEmail) ?? 'korisnica@luna.ba';
    _duzinaCiklusa = prefs.getInt(_kljucDuzinaCiklusa) ?? 28;
    _trajanjeMenstruacije = prefs.getInt(_kljucTrajanjeMenstruacije) ?? 5;
    notifyListeners();
  }

  /// Preuzima profil sa servera (GET /api/profil). Ako servera nema ili
  /// nema prijave, ostaju lokalni podaci.
  Future<void> ucitajSaServera() async {
    final token = _dohvatiToken?.call();
    if (token == null) return;

    try {
      final podaci = await _api.get('/api/profil', token: token);

      final ime = podaci['ime'];
      final ciklus = podaci['duzina_ciklusa'];
      final menstruacija = podaci['duzina_menstruacije'];

      if (ime is String && ime.trim().isNotEmpty) _ime = ime.trim();
      if (ciklus is num) _duzinaCiklusa = ciklus.toInt();
      if (menstruacija is num) _trajanjeMenstruacije = menstruacija.toInt();
      notifyListeners();

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kljucIme, _ime);
      await prefs.setInt(_kljucDuzinaCiklusa, _duzinaCiklusa);
      await prefs.setInt(_kljucTrajanjeMenstruacije, _trajanjeMenstruacije);
    } catch (_) {
      // Bez servera ostaju lokalni podaci.
    }
  }

  /// Ažurira i trajno čuva podatke profila: lokalno, pa na serveru (PUT /api/profil).
  Future<void> sacuvajProfil({
    required String ime,
    required String email,
    required int duzinaCiklusa,
    required int trajanjeMenstruacije,
  }) async {
    _ime = ime.trim();
    _email = email.trim();
    _duzinaCiklusa = duzinaCiklusa;
    _trajanjeMenstruacije = trajanjeMenstruacije;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kljucIme, _ime);
    await prefs.setString(_kljucEmail, _email);
    await prefs.setInt(_kljucDuzinaCiklusa, _duzinaCiklusa);
    await prefs.setInt(_kljucTrajanjeMenstruacije, _trajanjeMenstruacije);

    await _posaljiNaServer();
  }

  Future<void> _posaljiNaServer() async {
    final token = _dohvatiToken?.call();
    if (token == null) return;

    try {
      await _api.put(
        '/api/profil',
        {
          'ime': _ime,
          'duzina_ciklusa': _duzinaCiklusa,
          'duzina_menstruacije': _trajanjeMenstruacije,
        },
        token: token,
      );
    } catch (_) {
      // Ako server nije dostupan, izmjene ostaju samo na uređaju.
    }
  }

  /// Kad se prijavi drugi račun, profil dobija njegovo ime i email.
  /// Ako je isti račun već usklađen, ništa se ne mijenja, pa izmjene u profilu ostaju.
  Future<void> uskladiSaKorisnikom({
    required int id,
    required String ime,
    required String email,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getInt(_kljucKorisnikId) == id) return;

    _ime = ime.trim();
    _email = email.trim();
    notifyListeners();

    await prefs.setInt(_kljucKorisnikId, id);
    await prefs.setString(_kljucIme, _ime);
    await prefs.setString(_kljucEmail, _email);
  }
}