import 'package:flutter_test/flutter_test.dart';
import 'package:luna/data/modeli/ciklus.dart';
import 'package:luna/features/analitika/analitika_podaci.dart';

void main() {
  test('Bez ciklusa nema podataka', () {
    final p = AnalitikaPodaci.izracunaj([]);

    expect(p.imaPodataka, false);
    expect(p.prosjecnaDuzina, isNull);
  });

  test('Jedan ciklus nema razmaka, pa nema statistike', () {
    final p = AnalitikaPodaci.izracunaj([
      Ciklus(pocetak: DateTime(2026, 10, 1)),
    ]);

    expect(p.imaPodataka, false);
  });

  test('Redoviti ciklusi: prosjek, najkraći, najduži i trajanje', () {
    final p = AnalitikaPodaci.izracunaj([
      Ciklus(pocetak: DateTime(2026, 10, 1), kraj: DateTime(2026, 10, 5)),
      Ciklus(pocetak: DateTime(2026, 10, 29), kraj: DateTime(2026, 11, 2)),
      Ciklus(pocetak: DateTime(2026, 11, 27), kraj: DateTime(2026, 12, 1)),
      Ciklus(pocetak: DateTime(2026, 12, 28)),
    ]);

    expect(p.duzine, [28, 29, 31]);
    expect(p.prosjecnaDuzina, closeTo(29.33, 0.01));
    expect(p.najkraci, 28);
    expect(p.najduzi, 31);
    expect(p.raspon, 3);
    expect(p.trajanja, [5, 5, 5]);
    expect(p.prosjecnoTrajanje, 5);
    expect(p.imaOdstupanja, false);
  });

  test('Veliki raspon i prekratak ciklus su odstupanja', () {
    final p = AnalitikaPodaci.izracunaj([
      Ciklus(pocetak: DateTime(2026, 9, 1)),
      Ciklus(pocetak: DateTime(2026, 9, 21)),
      Ciklus(pocetak: DateTime(2026, 10, 21)),
    ]);

    expect(p.duzine, [20, 30]);
    expect(p.raspon, 10);
    expect(p.imaOdstupanja, true);
  });

  test('Poredak unosa ne utiče na rezultat', () {
    final p = AnalitikaPodaci.izracunaj([
      Ciklus(pocetak: DateTime(2026, 10, 29)),
      Ciklus(pocetak: DateTime(2026, 10, 1)),
    ]);

    expect(p.duzine, [28]);
  });
}