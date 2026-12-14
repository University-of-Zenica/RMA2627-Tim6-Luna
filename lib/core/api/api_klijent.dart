import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'api_konfiguracija.dart';

/// Greška koju vraća server ili mreža, s porukom na bosanskom.
class ApiGreska implements Exception {
  final String poruka;
  final int? status;

  const ApiGreska(this.poruka, [this.status]);

  @override
  String toString() => poruka;
}

class ApiKlijent {
  final http.Client _klijent;

  ApiKlijent({http.Client? klijent}) : _klijent = klijent ?? http.Client();

  Map<String, String> _zaglavlja(String? token) => {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Uri _adresa(String putanja) => Uri.parse('$adresaServera$putanja');

  Future<Map<String, dynamic>> get(String putanja, {String? token}) {
    return _izvrsi(
      () => _klijent.get(_adresa(putanja), headers: _zaglavlja(token)),
    );
  }

  Future<Map<String, dynamic>> post(
    String putanja,
    Map<String, dynamic> tijelo, {
    String? token,
  }) {
    return _izvrsi(
      () => _klijent.post(
        _adresa(putanja),
        headers: _zaglavlja(token),
        body: jsonEncode(tijelo),
      ),
    );
  }

  Future<Map<String, dynamic>> put(
    String putanja,
    Map<String, dynamic> tijelo, {
    String? token,
  }) {
    return _izvrsi(
      () => _klijent.put(
        _adresa(putanja),
        headers: _zaglavlja(token),
        body: jsonEncode(tijelo),
      ),
    );
  }

  Future<Map<String, dynamic>> _izvrsi(
    Future<http.Response> Function() zahtjev,
  ) async {
    try {
      final odgovor = await zahtjev().timeout(const Duration(seconds: 10));
      final podaci = odgovor.body.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(utf8.decode(odgovor.bodyBytes)) as Map<String, dynamic>;

      if (odgovor.statusCode >= 200 && odgovor.statusCode < 300) {
        return podaci;
      }
      throw ApiGreska(
        podaci['poruka'] as String? ?? 'Došlo je do greške.',
        odgovor.statusCode,
      );
    } on TimeoutException {
      throw const ApiGreska('Server ne odgovara. Pokušaj ponovo.');
    } on SocketException {
      throw const ApiGreska('Nema veze sa serverom.');
    } on http.ClientException {
      throw const ApiGreska('Nema veze sa serverom.');
    } on FormatException {
      throw const ApiGreska('Neispravan odgovor servera.');
    }
  }
}