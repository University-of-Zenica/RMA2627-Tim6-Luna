# Luna

Mobilna aplikacija za praćenje menstrualnog ciklusa (Flutter, Android).
Projektni zadatak iz predmeta Razvoj mobilnih aplikacija, UNZE, PTF 2026/2027.

## Tim (RMA2627-Tim6)
- **Adna Sarvan** – skeleton projekta i dizajn sistem, uvodni ekrani i ikona, REST servis za prijavu, autentifikacija, jezik i pristupačnost, početni ekran, analitika, PDF izvještaj, popravka modula članaka, sinhronizacija profila, README, koordinacija tima
- **Alma Ibrahimagić** – lokalna SQLite baza i repozitorij, kalendar i predikcija ciklusa, unos i historija simptoma, procjena ovulacije i plodnog prozora, temperatura i ovulacijski testovi
- **Hana Jašarević** – tema i palete, ekran profila i REST profil na serveru, početni model i ekran članaka, lokalne obavijesti i podsjetnici

## Funkcionalnosti
- Prijava i registracija (JWT), profil, teme, jezik (bosanski i engleski), pristupačnost
- Menstrualni kalendar s procjenom sljedeće menstruacije
- Simptomi i raspoloženje (unos, historija)
- Ovulacija, plodni dani, bazalna temperatura i ovulacijski testovi
- Obavijesti i podsjetnici (lokalne notifikacije)
- Analitika ciklusa i PDF izvještaj za ginekologa
- Edukativni članci po fazama ciklusa (REST, s lokalnim SQLite kešom)

## Tehnologije
- Flutter / Dart, Provider
- SQLite (sqflite): lokalni podaci o ciklusu, simptomima, temperaturi i podsjetnicima
- REST backend: Node.js, Express, JWT, SQLite

## Pokretanje backenda
Potreban je Node.js 22 ili noviji.
```bash
cd backend
npm install
copy .env.example .env   # pa u .env upiši vlastitu JWT_TAJNA
npm run dev
```
Server radi na `http://localhost:3000`. Provjera: `http://localhost:3000/api/zdravlje`.

### Endpointi
| GET | `/api/zdravlje` | provjera da servis radi |
| Metoda | Putanja | Opis |
|---|---|---|
| POST | `/api/auth/registracija` | `{ime, email, lozinka}` |
| POST | `/api/auth/prijava` | `{email, lozinka}`, vraća `{token, korisnik}` |
| GET | `/api/profil` | profil prijavljenog korisnika (JWT) |
| PUT | `/api/profil` | `{ime, duzina_ciklusa, duzina_menstruacije}` (JWT) |
| GET | `/api/clanci?faza=...` | edukativni članci, faza je opciona |

JWT se šalje u zaglavlju `Authorization: Bearer <token>`.

## Pokretanje aplikacije
```bash
flutter pub get
flutter run
```
- **Android emulator:** aplikacija sama koristi `http://10.0.2.2:3000`.
- **Pravi telefon preko USB-a:**
  ```bash
  adb reverse tcp:3000 tcp:3000
  flutter run --dart-define=API_URL=http://localhost:3000
  ```
- **Pravi telefon preko WiFi-ja:** računar i telefon na istoj mreži, a adresa je IP računara:
  `flutter run --dart-define=API_URL=http://<IP-računara>:3000`
- **APK:** `flutter build apk --dart-define=API_URL=http://<IP-računara>:3000`

## Testovi
```bash
flutter test
```

## Struktura
- `lib/core/`: teme, zajednički widgeti, API klijent, prevodi, pomoćne funkcije
- `lib/data/`: SQLite baza, repozitoriji, modeli
- `lib/features/`: ekrani po funkcionalnostima
- `backend/`: REST servis

### Pokretanje backenda
U folderu `backend/` pokrenuti: `npm.cmd start`.
Za testiranje na fizičkom Android uređaju preko USB-a: `adb reverse tcp:3000 tcp:3000`.