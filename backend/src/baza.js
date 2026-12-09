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
  )
`);

module.exports = baza;