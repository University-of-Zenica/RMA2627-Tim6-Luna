const express = require('express');
const cors = require('cors');
const authRute = require('./rute/auth');
const profilRute = require('./rute/profil');
const clanciRute = require('./rute/clanci');
const ubaciClanke = require('./seedClanci');

if (!process.env.JWT_TAJNA) {
  console.error('Nedostaje JWT_TAJNA u .env fajlu.');
  process.exit(1);
}

const app = express();

app.use(cors());
app.use(express.json());

app.get('/api/zdravlje', (req, res) => {
  res.json({ status: 'ok' });
});

app.use('/api/auth', authRute);
app.use('/api/profil', profilRute);
app.use('/api/clanci', clanciRute);
app.use((req, res) => {
  res.status(404).json({ poruka: 'Ruta ne postoji.' });
});

app.use((err, req, res, next) => {
  console.error(err);
  res.status(err.status || 500).json({ poruka: 'Greška na serveru.' });
});
ubaciClanke(); // puni tabelu početnim člancima ako je prazna
const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`Luna backend radi na http://localhost:${PORT}`);
});