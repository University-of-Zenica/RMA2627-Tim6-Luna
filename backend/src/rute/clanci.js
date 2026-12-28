const express = require('express');
const baza = require('../baza');

const ruter = express.Router();
const FAZE = ['menstrualna', 'folikularna', 'ovulacija', 'lutealna'];

// GET /api/clanci                   -> svi članci (bosanski)
// GET /api/clanci?lang=en           -> svi članci (engleski)
// GET /api/clanci?faza=...&lang=en  -> članci za jednu fazu na engleskom
ruter.get('/', (req, res) => {
  const { faza, lang } = req.query;

  if (faza !== undefined && !FAZE.includes(faza)) {
    return res.status(400).json({ poruka: 'Nepoznata faza ciklusa.' });
  }

  const jeEn = lang === 'en';
  const kolone = jeEn
    ? `id, COALESCE(naslov_en, naslov) AS naslov, faza, COALESCE(kategorija_en, kategorija) AS kategorija, COALESCE(sadrzaj_en, sadrzaj) AS sadrzaj, vrijeme_citanja`
    : 'id, naslov, faza, kategorija, sadrzaj, vrijeme_citanja';

  const clanci = faza
    ? baza.prepare(`SELECT ${kolone} FROM clanci WHERE faza = ? ORDER BY id`).all(faza)
    : baza.prepare(`SELECT ${kolone} FROM clanci ORDER BY id`).all();

  res.json({ clanci });
});

module.exports = ruter;