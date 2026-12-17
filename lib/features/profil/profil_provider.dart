import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Upravlja podacima korisničkog profila i čuva ih lokalno.
class ProfilProvider extends ChangeNotifier {
  static const _kljucIme = 'profil_ime';
  static const _kljucEmail = 'profil_email';
  static const _kljucDuzinaCiklusa = 'profil_duzina_ciklusa';
  static const _kljucTrajanjeMenstruacije = 'profil_trajanje_menstruacije';
  static const _kljucKorisnikId = 'profil_korisnik_id';

  String _ime = 'Korisnica';
  String _email = 'korisnica@luna.ba';
  int _duzinaCiklusa = 28;
  int _trajanjeMenstruacije = 5;

  String get ime => _ime;
  String get email => _email;
  int get duzinaCiklusa => _duzinaCiklusa;
  int get trajanjeMenstruacije => _trajanjeMenstruacije;

  /// Inicijal za avatar krug (npr. 'H' za 'Hana').
  String get inicijal => _ime.trim().isNotEmpty ? _ime.trim()[0].toUpperCase() : 'L';

  /// Učitava sačuvane podatke profila iz lokalne memorije.
  Future<void> ucitajProfil() async {
    final prefs = await SharedPreferences.getInstance();
    _ime = prefs.getString(_kljucIme) ?? 'Korisnica';
    _email = prefs.getString(_kljucEmail) ?? 'korisnica@luna.ba';
    _duzinaCiklusa = prefs.getInt(_kljucDuzinaCiklusa) ?? 28;
    _trajanjeMenstruacije = prefs.getInt(_kljucTrajanjeMenstruacije) ?? 5;
    notifyListeners();
  }

  /// Ažurira i trajno čuva podatke korisničkog profila.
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