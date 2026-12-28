import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:luna/core/api/api_klijent.dart';
import 'package:luna/features/clanci/clanak.dart';
import 'package:luna/features/clanci/clanci_kes.dart';
import 'package:luna/features/clanci/clanci_provider.dart';

class _LazniKes extends ClanciKes {
  List<Clanak> spremljeno = [];

  @override
  Future<List<Clanak>> dohvati() async => spremljeno;

  @override
  Future<void> spremi(List<Clanak> clanci) async => spremljeno = clanci;
}

final _odgovor = jsonEncode({
  'clanci': [
    {'id': 1, 'naslov': 'A', 'faza': 'menstrualna', 'kategorija': 'Higijena', 'sadrzaj': 'tekst', 'vrijeme_citanja': 3},
    {'id': 2, 'naslov': 'B', 'faza': 'lutealna', 'kategorija': 'PMS', 'sadrzaj': 'tekst', 'vrijeme_citanja': 4},
    {'id': 3, 'naslov': 'C', 'faza': 'lutealna', 'kategorija': 'PMS', 'sadrzaj': 'tekst', 'vrijeme_citanja': 5},
  ],
});

ClanciProvider _provider({required bool serverRadi, ClanciKes? kes}) {
  final klijent = MockClient((zahtjev) async {
    if (!serverRadi) throw http.ClientException('nema veze');
    return http.Response(_odgovor, 200);
  });
  return ClanciProvider(
    api: ApiKlijent(klijent: klijent),
    kes: kes ?? _LazniKes(),
  );
}

void main() {
  test('Učitava članke sa servera i filtrira po fazi', () async {
    final provider = _provider(serverRadi: true);
    await provider.ucitaj();

    expect(provider.izKesa, false);
    expect(provider.clanci.length, 3);

    provider.postaviFazu('lutealna');
    expect(provider.clanci.map((c) => c.naslov), ['B', 'C']);
  });

  test('Kad servera nema, koristi se keš', () async {
    final kes = _LazniKes();

    await _provider(serverRadi: true, kes: kes).ucitaj();
    expect(kes.spremljeno.length, 3);

    final offline = _provider(serverRadi: false, kes: kes);
    await offline.ucitaj();

    expect(offline.izKesa, true);
    expect(offline.svi.length, 3);
  });

  test('Savjet dana je stabilan tokom dana i mijenja se po danima', () async {
    final provider = _provider(serverRadi: true);
    await provider.ucitaj();

    // Samo dva članka su u lutealnoj fazi: B, C
    expect(provider.savjetDana(faza: 'lutealna', danas: DateTime(2026, 1, 1))?.naslov, 'B');
    expect(provider.savjetDana(faza: 'lutealna', danas: DateTime(2026, 1, 2))?.naslov, 'C');
    expect(provider.savjetDana(faza: 'lutealna', danas: DateTime(2026, 1, 3))?.naslov, 'B');

    // Faza bez članaka vraća članak iz svih
    expect(provider.savjetDana(faza: 'ovulacija', danas: DateTime(2026, 1, 1))?.naslov, 'A');
  });
}