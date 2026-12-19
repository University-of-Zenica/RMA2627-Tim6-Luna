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
`);

module.exports = baza;