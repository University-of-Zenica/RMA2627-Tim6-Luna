import '../../data/baza/baza_podataka.dart';
import 'clanak.dart';

/// Lokalna kopija članaka (tabela clanci_kes), za čitanje bez interneta.
class ClanciKes {
  Future<List<Clanak>> dohvati() async {
    final db = await BazaPodataka.instanca.baza;
    final redovi = await db.query('clanci_kes', orderBy: 'id');

    return redovi.map((red) {
      final sadrzaj = red['sadrzaj'] as String;
      return Clanak(
        id: red['id'] as int,
        naslov: red['naslov'] as String,
        faza: (red['faza'] as String?) ?? '',
        kategorija: (red['kategorija'] as String?) ?? '',
        sadrzaj: sadrzaj,
        vrijemeCitanja: _procijeniVrijeme(sadrzaj),
      );
    }).toList();
  }

  /// Zamjenjuje cijeli keš svježom listom sa servera.
  Future<void> spremi(List<Clanak> clanci) async {
    final db = await BazaPodataka.instanca.baza;
    await db.transaction((txn) async {
      await txn.delete('clanci_kes');
      for (final clanak in clanci) {
        await txn.insert('clanci_kes', {
          'id': clanak.id,
          'naslov': clanak.naslov,
          'sadrzaj': clanak.sadrzaj,
          'faza': clanak.faza,
          'kategorija': clanak.kategorija,
        });
      }
    });
  }

  /// Tabela keša nema kolonu za vrijeme čitanja, pa ga računamo (oko 200 riječi u minuti).
  static int _procijeniVrijeme(String tekst) {
    final rijeci = tekst.trim().split(RegExp(r'\s+')).length;
    final minute = (rijeci / 200).ceil();
    return minute < 1 ? 1 : minute;
  }
}