import 'package:flutter_test/flutter_test.dart';
import 'package:luna/data/modeli/ciklus.dart';
import 'package:luna/data/modeli/faza_ciklusa.dart';
import 'package:luna/features/dashboard/dashboard_podaci.dart';

void main() {
  final ciklusi = [
    Ciklus(pocetak: DateTime(2026, 12, 1), kraj: DateTime(2026, 12, 5)),
  ];

  DashboardPodaci izracunaj(DateTime danas) => DashboardPodaci.izracunaj(
        ciklusi,
        duzinaCiklusa: 28,
        danas: danas,
      )!;

  test('Bez ciklusa nema podataka', () {
    expect(DashboardPodaci.izracunaj([], duzinaCiklusa: 28), isNull);
  });

  test('Folikularna faza i plodni prozor 14. 12.', () {
    final p = izracunaj(DateTime(2026, 12, 14));

    expect(p.faza, FazaCiklusa.folikularna);
    expect(p.sljedecaMenstruacija, DateTime(2026, 12, 29));
    expect(p.danaDoMenstruacije, 15);
    expect(p.danCiklusa, 14);
    expect(p.ovulacija, DateTime(2026, 12, 15));
    expect(p.plodniPocetak, DateTime(2026, 12, 10));
    expect(p.plodniKraj, DateTime(2026, 12, 16));
    expect(p.plodniStatus, PlodniStatus.utoku);
  });

  test('Menstrualna faza 3. 12. i plodni prozor tek dolazi', () {
    final p = izracunaj(DateTime(2026, 12, 3));

    expect(p.faza, FazaCiklusa.menstrualna);
    expect(p.plodniStatus, PlodniStatus.uskoro);
  });

  test('Ovulacija 15. 12.', () {
    expect(izracunaj(DateTime(2026, 12, 15)).faza, FazaCiklusa.ovulacija);
  });

  test('Lutealna faza 20. 12. i plodni prozor je prošao', () {
    final p = izracunaj(DateTime(2026, 12, 20));

    expect(p.faza, FazaCiklusa.lutealna);
    expect(p.plodniStatus, PlodniStatus.proslo);
  });

  test('Kašnjenje: dan nakon procijenjenog početka je -1', () {
    expect(izracunaj(DateTime(2026, 12, 30)).danaDoMenstruacije, -1);
  });
}