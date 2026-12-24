import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:luna/core/api/api_klijent.dart';
import 'package:luna/features/profil/profil_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Učitava profil sa servera s tokenom', () async {
    final klijent = MockClient((zahtjev) async {
      expect(zahtjev.method, 'GET');
      expect(zahtjev.headers['Authorization'], 'Bearer abc');
      return http.Response(
        jsonEncode({
          'id': 1,
          'ime': 'Adna',
          'email': 'a@t.ba',
          'duzina_ciklusa': 31,
          'duzina_menstruacije': 6,
        }),
        200,
      );
    });
    final profil = ProfilProvider(
      api: ApiKlijent(klijent: klijent),
      dohvatiToken: () => 'abc',
    );

    await profil.ucitajSaServera();

    expect(profil.ime, 'Adna');
    expect(profil.duzinaCiklusa, 31);
    expect(profil.trajanjeMenstruacije, 6);
  });

  test('Kad servera nema, ostaju lokalni podaci', () async {
    final klijent = MockClient((_) async {
      throw http.ClientException('nema veze');
    });
    final profil = ProfilProvider(
      api: ApiKlijent(klijent: klijent),
      dohvatiToken: () => 'abc',
    );

    await profil.ucitajSaServera();

    expect(profil.duzinaCiklusa, 28);
    expect(profil.trajanjeMenstruacije, 5);
  });

  test('Čuvanje profila šalje PUT na server', () async {
    String? metoda;
    Map<String, dynamic>? tijelo;
    final klijent = MockClient((zahtjev) async {
      metoda = zahtjev.method;
      tijelo = jsonDecode(zahtjev.body) as Map<String, dynamic>;
      return http.Response(jsonEncode({'poruka': 'ok'}), 200);
    });
    final profil = ProfilProvider(
      api: ApiKlijent(klijent: klijent),
      dohvatiToken: () => 'abc',
    );

    await profil.sacuvajProfil(
      ime: 'Adna',
      email: 'a@t.ba',
      duzinaCiklusa: 30,
      trajanjeMenstruacije: 6,
    );

    expect(metoda, 'PUT');
    expect(tijelo?['duzina_ciklusa'], 30);
    expect(tijelo?['duzina_menstruacije'], 6);
    expect(profil.duzinaCiklusa, 30);
  });

  test('Bez prijave nema poziva servera', () async {
    var pozivi = 0;
    final klijent = MockClient((_) async {
      pozivi++;
      return http.Response('{}', 200);
    });
    final profil = ProfilProvider(
      api: ApiKlijent(klijent: klijent),
      dohvatiToken: () => null,
    );

    await profil.ucitajSaServera();
    await profil.sacuvajProfil(
      ime: 'A',
      email: 'a@t.ba',
      duzinaCiklusa: 28,
      trajanjeMenstruacije: 5,
    );

    expect(pozivi, 0);
  });
}