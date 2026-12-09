const jwt = require('jsonwebtoken');

/// Zaštićene rute: traži zaglavlje "Authorization: Bearer <token>".
function provjeriToken(req, res, next) {
  const zaglavlje = req.headers.authorization || '';
  const [tip, token] = zaglavlje.split(' ');

  if (tip !== 'Bearer' || !token) {
    return res.status(401).json({ poruka: 'Prijava je obavezna.' });
  }

  try {
    req.korisnik = jwt.verify(token, process.env.JWT_TAJNA);
    next();
  } catch {
    res.status(401).json({ poruka: 'Token je neispravan ili je istekao.' });
  }
}

module.exports = provjeriToken;