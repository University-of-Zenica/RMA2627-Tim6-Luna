# Luna

Mobilna aplikacija za praćenje menstrualnog ciklusa (Flutter, Android).
Projektni zadatak iz predmeta Razvoj mobilnih aplikacija, UNZE, PTF 2026/2027.

## Tim
- Adna Sarvan
- Alma Ibrahimagić
- Hana Jašarević

## Tehnologije
- Flutter / Dart, Provider
- SQLite (sqflite): lokalni podaci o ciklusu
- REST backend: Node.js, Express, JWT

## Pokretanje aplikacije
```bash
flutter pub get
flutter run
```

## Pokretanje backenda
Potreban je Node.js 22 ili noviji.
```bash
cd backend
npm install
copy .env.example .env   # pa u .env upiši svoju JWT_TAJNA
npm run dev
```
Server radi na `http://localhost:3000`. Provjera: `http://localhost:3000/api/zdravlje`.

Endpointi:
- `POST /api/auth/registracija` `{ime, email, lozinka}`
- `POST /api/auth/prijava` `{email, lozinka}` vraća `{token, korisnik}`

## Struktura
- `lib/core/`: teme, zajednički widgeti, API klijent, pomoćne funkcije
- `lib/data/`: baza, repozitoriji, modeli
- `lib/features/`: ekrani po funkcionalnostima
- `backend/`: REST servis