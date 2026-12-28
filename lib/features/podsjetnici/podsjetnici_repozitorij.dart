import 'package:sqflite/sqflite.dart';
import '../../data/baza/baza_podataka.dart';
import 'podsjetnik_model.dart';

class PodsjetniciRepozitorij {
  static const String _tabela = 'podsjetnici';

  Future<Database> get _db async => BazaPodataka.instanca.baza;

  Future<List<Podsjetnik>> dohvatiSve() async {
    final db = await _db;
    final redovi = await db.query(
      _tabela,
      orderBy: 'datum_vrijeme ASC',
    );
    return redovi.map(Podsjetnik.fromMap).toList();
  }

  Future<int> dodaj(Podsjetnik podsjetnik) async {
    final db = await _db;
    return db.insert(
      _tabela,
      podsjetnik.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> azuriraj(Podsjetnik podsjetnik) async {
    final db = await _db;
    return db.update(
      _tabela,
      podsjetnik.toMap(),
      where: 'id = ?',
      whereArgs: [podsjetnik.id],
    );
  }

  Future<int> obrisi(int id) async {
    final db = await _db;
    return db.delete(
      _tabela,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}