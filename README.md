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
Backend se dodaje u folder `backend/`. Upute će biti dopunjene.

## Struktura
- `lib/core/`: teme, zajednički widgeti, API klijent, pomoćne funkcije
- `lib/data/`: baza, repozitoriji, modeli
- `lib/features/`: ekrani po funkcionalnostima
- `backend/`: REST servis