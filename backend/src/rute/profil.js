const express = require('express');
const baza = require('../baza');
const provjeriToken = require('../middleware/provjeriToken');

const router = express.Router();

// Sve rute za profil traže važeći JWT token
router.use(provjeriToken);

// GET /api/profil - vraća podatke korisnika i profila ciklusa
router.get('/', (req, res) => {
    const korisnikId = req.korisnik.id;

    const podaci = baza
        .prepare(
            `SELECT k.id, k.ime, k.email,
              p.godiste,
              COALESCE(p.duzina_ciklusa, 28) AS duzina_ciklusa,
              COALESCE(p.duzina_menstruacije, 5) AS duzina_menstruacije,
              COALESCE(p.cilj, 'Praćenje ciklusa') AS cilj
       FROM korisnici k
       LEFT JOIN profili p ON p.korisnik_id = k.id
       WHERE k.id = ?`
        )
        .get(korisnikId);

    if (!podaci) {
        return res.status(404).json({ poruka: 'Korisnik nije pronađen.' });
    }

    res.json(podaci);
});

// PUT /api/profil - ažurira ime i parametre ciklusa
router.put('/', (req, res) => {
    const korisnikId = req.korisnik.id;
    const { ime, godiste, duzina_ciklusa, duzina_menstruacije, cilj } = req.body;

    if (ime !== undefined && String(ime).trim().length < 2) {
        return res.status(400).json({ poruka: 'Ime mora imati bar 2 znaka.' });
    }

    const ciklus = Number(duzina_ciklusa ?? 28);
    const menstruacija = Number(duzina_menstruacije ?? 5);

    if (Number.isNaN(ciklus) || ciklus < 18 || ciklus > 60) {
        return res.status(400).json({ poruka: 'Dužina ciklusa mora biti između 18 i 60 dana.' });
    }

    if (Number.isNaN(menstruacija) || menstruacija < 1 || menstruacija > 15) {
        return res.status(400).json({ poruka: 'Dužina menstruacije mora biti između 1 i 15 dana.' });
    }

    if (ime !== undefined) {
        baza
            .prepare('UPDATE korisnici SET ime = ? WHERE id = ?')
            .run(String(ime).trim(), korisnikId);
    }

    baza
        .prepare(
            `INSERT INTO profili (korisnik_id, godiste, duzina_ciklusa, duzina_menstruacije, cilj, azuriran)
       VALUES (?, ?, ?, ?, ?, datetime('now'))
       ON CONFLICT(korisnik_id) DO UPDATE SET
         godiste = excluded.godiste,
         duzina_ciklusa = excluded.duzina_ciklusa,
         duzina_menstruacije = excluded.duzina_menstruacije,
         cilj = excluded.cilj,
         azuriran = datetime('now')`
        )
        .run(
            korisnikId,
            godiste ? Number(godiste) : null,
            ciklus,
            menstruacija,
            cilj ? String(cilj).trim() : 'Praćenje ciklusa'
        );

    const azurirani = baza
        .prepare(
            `SELECT k.id, k.ime, k.email,
              p.godiste, p.duzina_ciklusa, p.duzina_menstruacije, p.cilj
       FROM korisnici k
       LEFT JOIN profili p ON p.korisnik_id = k.id
       WHERE k.id = ?`
        )
        .get(korisnikId);

    res.json({ poruka: 'Profil je uspješno ažuriran.', profil: azurirani });
});

module.exports = router;