import 'package:sqflite/sqflite.dart';
import '../../core/utils/datum_pomocnik.dart';
import '../baza/baza_podataka.dart';
import '../modeli/ciklus.dart';
import '../modeli/dnevni_unos.dart';
import '../modeli/ovulacijski_test.dart';
import '../modeli/temperatura.dart';
import '../../core/utils/predikcija_ciklusa.dart';
import '../modeli/faza_ciklusa.dart';
import '../modeli/plodni_prozor.dart';

/// Jedino mjesto u aplikaciji gdje se piše SQL za podatke o ciklusu.
class CiklusRepozitorij {
  final BazaPodataka _bazaPodataka;

  CiklusRepozitorij({BazaPodataka? bazaPodataka})
      : _bazaPodataka = bazaPodataka ?? BazaPodataka.instanca;

  // ---------- Ciklusi ----------

  /// Svi ciklusi, najnoviji prvi.
  Future<List<Ciklus>> dohvatiCikluse() async {
    final db = await _bazaPodataka.baza;
    final redovi = await db.query('ciklusi', orderBy: 'pocetak DESC');
    return redovi.map(Ciklus.izMape).toList();
  }

  /// Vraća id novog reda.
  Future<int> dodajCiklus(Ciklus ciklus) async {
    final db = await _bazaPodataka.baza;
    return db.insert('ciklusi', ciklus.uMapu());
  }

  Future<void> azurirajCiklus(Ciklus ciklus) async {
    final db = await _bazaPodataka.baza;
    await db.update(
      'ciklusi',
      ciklus.uMapu(),
      where: 'id = ?',
      whereArgs: [ciklus.id],
    );
  }

  Future<void> obrisiCiklus(int id) async {
    final db = await _bazaPodataka.baza;
    await db.delete('ciklusi', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Dnevni unosi ----------

  /// Unos za taj datum, ili null ako ga nema.
  Future<DnevniUnos?> dohvatiDnevniUnos(DateTime datum) async {
    final db = await _bazaPodataka.baza;
    final redovi = await db.query(
      'dnevni_unosi',
      where: 'datum = ?',
      whereArgs: [DatumPomocnik.uTekst(datum)],
      limit: 1,
    );
    if (redovi.isEmpty) return null;
    return DnevniUnos.izMape(redovi.first);
  }

  /// Svi unosi, najnoviji prvi.
  Future<List<DnevniUnos>> dohvatiDnevneUnose() async {
    final db = await _bazaPodataka.baza;
    final redovi = await db.query('dnevni_unosi', orderBy: 'datum DESC');
    return redovi.map(DnevniUnos.izMape).toList();
  }

    /// Unosi za jedan mjesec, najnoviji prvi.
  Future<List<DnevniUnos>> dohvatiDnevneUnoseZaMjesec(DateTime mjesec) async {
    final db = await _bazaPodataka.baza;
    final prefiks = DatumPomocnik.uTekst(mjesec).substring(0, 7); // "2026-12"
    final redovi = await db.query(
      'dnevni_unosi',
      where: 'datum LIKE ?',
      whereArgs: ['$prefiks-%'],
      orderBy: 'datum DESC',
    );
    return redovi.map(DnevniUnos.izMape).toList();
  }

  /// Ako unos za taj datum već postoji, zamjenjuje ga.
  Future<void> spremiDnevniUnos(DnevniUnos unos) async {
    final db = await _bazaPodataka.baza;
    await db.insert(
      'dnevni_unosi',
      unos.uMapu(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> obrisiDnevniUnos(int id) async {
    final db = await _bazaPodataka.baza;
    await db.delete('dnevni_unosi', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Temperature ----------

  Future<List<Temperatura>> dohvatiTemperature() async {
    final db = await _bazaPodataka.baza;
    final redovi = await db.query('temperature', orderBy: 'datum ASC');
    return redovi.map(Temperatura.izMape).toList();
  }

  /// Ako temperatura za taj datum već postoji, zamjenjuje je.
  Future<void> spremiTemperaturu(Temperatura temperatura) async {
    final db = await _bazaPodataka.baza;
    await db.insert(
      'temperature',
      temperatura.uMapu(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> obrisiTemperaturu(int id) async {
    final db = await _bazaPodataka.baza;
    await db.delete('temperature', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Ovulacijski testovi ----------

  Future<List<OvulacijskiTest>> dohvatiOvulacijskeTestove() async {
    final db = await _bazaPodataka.baza;
    final redovi = await db.query('ovulacijski_testovi', orderBy: 'datum DESC');
    return redovi.map(OvulacijskiTest.izMape).toList();
  }

  Future<int> dodajOvulacijskiTest(OvulacijskiTest test) async {
    final db = await _bazaPodataka.baza;
    return db.insert('ovulacijski_testovi', test.uMapu());
  }

  Future<void> obrisiOvulacijskiTest(int id) async {
    final db = await _bazaPodataka.baza;
    await db.delete('ovulacijski_testovi', where: 'id = ?', whereArgs: [id]);
  }

    // ---------- Predikcija (koristi je i Adin dashboard) ----------

  /// Procijenjeni prvi dan sljedeće menstruacije, ili null ako nema ciklusa.
  Future<DateTime?> procijeniSljedecuMenstruaciju({
    int zadanaDuzina = PredikcijaCiklusa.zadanaDuzinaCiklusa,
  }) async {
    final ciklusi = await dohvatiCikluse();
    return PredikcijaCiklusa.sljedecaMenstruacija(
      ciklusi,
      zadanaDuzina: zadanaDuzina,
    );
  }

  /// Trenutna faza ciklusa, ili null ako nema ciklusa.
  Future<FazaCiklusa?> trenutnaFaza({
    int zadanaDuzina = PredikcijaCiklusa.zadanaDuzinaCiklusa,
  }) async {
    final ciklusi = await dohvatiCikluse();
    return PredikcijaCiklusa.trenutnaFaza(ciklusi, zadanaDuzina: zadanaDuzina);
  }
  /// Najbliži plodni prozor (za Adin dashboard), ili null ako nema ciklusa.
  Future<PlodniProzor?> plodniProzor({
    int zadanaDuzina = PredikcijaCiklusa.zadanaDuzinaCiklusa,
  }) async {
    final ciklusi = await dohvatiCikluse();
    return PredikcijaCiklusa.sljedeciPlodniProzor(
      ciklusi,
      zadanaDuzina: zadanaDuzina,
    );
  }
}