import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Jedina tačka pristupa lokalnoj SQLite bazi (singleton).
class BazaPodataka {
  // Privatni konstruktor: niko izvana ne može napraviti novu instancu.
  BazaPodataka._privatni();

  // Jedina instanca u cijeloj aplikaciji.
  static final BazaPodataka instanca = BazaPodataka._privatni();

  static const String _nazivBaze = 'luna.db';
  static const int _verzijaBaze = 1;

  Database? _baza;

  /// Otvara bazu samo pri prvom pozivu, poslije vraća istu konekciju.
  Future<Database> get baza async {
    _baza ??= await _otvoriBazu();
    return _baza!;
  }

  Future<Database> _otvoriBazu() async {
    final putanja = join(await getDatabasesPath(), _nazivBaze);
    return openDatabase(
      putanja,
      version: _verzijaBaze,
      onCreate: _kreirajTabele,
      onUpgrade: _nadogradiBazu,
    );
  }

  /// Poziva se samo kad baza još ne postoji (prvo pokretanje).
  Future<void> _kreirajTabele(Database db, int verzija) async {
    await db.execute('''
      CREATE TABLE ciklusi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        pocetak TEXT NOT NULL,
        kraj TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE dnevni_unosi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        datum TEXT NOT NULL UNIQUE,
        bol INTEGER,
        grcevi INTEGER,
        pms INTEGER,
        raspolozenje TEXT,
        energija INTEGER,
        san REAL,
        biljeska TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE temperature (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        datum TEXT NOT NULL UNIQUE,
        vrijednost REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ovulacijski_testovi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        datum TEXT NOT NULL,
        rezultat TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE podsjetnici (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tip TEXT NOT NULL,
        naslov TEXT NOT NULL,
        datum_vrijeme TEXT NOT NULL,
        ponavljanje TEXT,
        aktivan INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE clanci_kes (
        id INTEGER PRIMARY KEY,
        naslov TEXT NOT NULL,
        sadrzaj TEXT NOT NULL,
        faza TEXT,
        kategorija TEXT
      )
    ''');
  }

  /// Poziva se kad povećamo _verzijaBaze. Za sada nema migracija.
  Future<void> _nadogradiBazu(
      Database db, int staraVerzija, int novaVerzija) async {
    // Primjer za budućnost (verzija 2):
    // if (staraVerzija < 2) {
    //   await db.execute('ALTER TABLE dnevni_unosi ADD COLUMN nova_kolona TEXT');
    // }
  }

  Future<void> zatvori() async {
    await _baza?.close();
    _baza = null;
  }
}