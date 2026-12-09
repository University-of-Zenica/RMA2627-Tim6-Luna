const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const baza = require('../baza');

const ruter = express.Router();
const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

// POST /api/auth/registracija  {ime, email, lozinka}
ruter.post('/registracija', async (req, res) => {
  const { ime, email, lozinka } = req.body ?? {};

  if (typeof ime !== 'string' || ime.trim().length < 2) {
    return res.status(400).json({ poruka: 'Ime mora imati bar 2 znaka.' });
  }
  if (typeof email !== 'string' || !EMAIL_REGEX.test(email.trim())) {
    return res.status(400).json({ poruka: 'Unesite ispravan email.' });
  }
  if (typeof lozinka !== 'string' || lozinka.length < 6) {
    return res.status(400).json({ poruka: 'Lozinka mora imati bar 6 znakova.' });
  }

  const emailMali = email.trim().toLowerCase();

  const postojeci = baza
    .prepare('SELECT id FROM korisnici WHERE email = ?')
    .get(emailMali);
  if (postojeci) {
    return res.status(409).json({ poruka: 'Račun s ovim emailom već postoji.' });
  }

  const hash = await bcrypt.hash(lozinka, 10);
  const rezultat = baza
    .prepare('INSERT INTO korisnici (ime, email, lozinka_hash) VALUES (?, ?, ?)')
    .run(ime.trim(), emailMali, hash);

  res.status(201).json({
    korisnik: {
      id: Number(rezultat.lastInsertRowid),
      ime: ime.trim(),
      email: emailMali,
    },
  });
});

// POST /api/auth/prijava  {email, lozinka} -> {token, korisnik}
ruter.post('/prijava', async (req, res) => {
  const { email, lozinka } = req.body ?? {};

  if (typeof email !== 'string' || typeof lozinka !== 'string') {
    return res.status(400).json({ poruka: 'Email i lozinka su obavezni.' });
  }

  const korisnik = baza
    .prepare('SELECT * FROM korisnici WHERE email = ?')
    .get(email.trim().toLowerCase());

  const ispravna =
    korisnik && (await bcrypt.compare(lozinka, korisnik.lozinka_hash));
  if (!ispravna) {
    return res.status(401).json({ poruka: 'Pogrešan email ili lozinka.' });
  }

  const token = jwt.sign(
    { id: korisnik.id, email: korisnik.email },
    process.env.JWT_TAJNA,
    { expiresIn: '7d' },
  );

  res.json({
    token,
    korisnik: { id: korisnik.id, ime: korisnik.ime, email: korisnik.email },
  });
});

module.exports = ruter;