const express = require('express');
const baza = require('../baza');

const ruter = express.Router();
const FAZE = ['menstrualna', 'folikularna', 'ovulacija', 'lutealna'];

const KOLONE = 'id, naslov, faza, kategorija, sadrzaj, vrijeme_citanja';

// GET /api/clanci            -> svi članci
// GET /api/clanci?faza=...   -> članci za jednu fazu ciklusa
ruter.get('/', (req, res) => {
  const { faza } = req.query;

  if (faza !== undefined && !FAZE.includes(faza)) {
    return res.status(400).json({ poruka: 'Nepoznata faza ciklusa.' });
  }

  const clanci = faza
    ? baza.prepare(`SELECT ${KOLONE} FROM clanci WHERE faza = ? ORDER BY id`).all(faza)
    : baza.prepare(`SELECT ${KOLONE} FROM clanci ORDER BY id`).all();

  res.json({ clanci });
});

module.exports = ruter;