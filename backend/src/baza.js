const { DatabaseSync } = require('node:sqlite');
const path = require('node:path');

const baza = new DatabaseSync(path.join(__dirname, '..', 'luna.db'));

baza.exec(`
  CREATE TABLE IF NOT EXISTS korisnici (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    ime TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE,
    lozinka_hash TEXT NOT NULL,
    kreiran TEXT NOT NULL DEFAULT (datetime('now'))
  );

  CREATE TABLE IF NOT EXISTS profili (
    korisnik_id INTEGER PRIMARY KEY,
    godiste INTEGER,
    duzina_ciklusa INTEGER NOT NULL DEFAULT 28,
    duzina_menstruacije INTEGER NOT NULL DEFAULT 5,
    cilj TEXT NOT NULL DEFAULT 'Praćenje ciklusa',
    azuriran TEXT NOT NULL DEFAULT (datetime('now')),
    FOREIGN KEY (korisnik_id) REFERENCES korisnici(id) ON DELETE CASCADE
  );

  CREATE TABLE IF NOT EXISTS clanci (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    naslov TEXT NOT NULL,
    faza TEXT NOT NULL,
    kategorija TEXT NOT NULL,
    sadrzaj TEXT NOT NULL,
    vrijeme_citanja INTEGER NOT NULL DEFAULT 3,
    kreiran TEXT NOT NULL DEFAULT (datetime('now'))
  );
`);

module.exports = baza;