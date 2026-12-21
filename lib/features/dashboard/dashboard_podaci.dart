import '../../core/utils/datum_pomocnik.dart';
import '../../core/utils/predikcija_ciklusa.dart';
import '../../data/modeli/ciklus.dart';
import '../../data/modeli/faza_ciklusa.dart';

enum PlodniStatus { uskoro, utoku, proslo }

/// Sve što dashboard prikazuje, izračunato iz liste ciklusa.
/// Sve je PROCJENA zasnovana na prethodnim ciklusima.
class DashboardPodaci {
  static const int plodniDanaPrijeOvulacije = 5;
  static const int plodniDanaPoslijeOvulacije = 1;

  final FazaCiklusa? faza;
  final DateTime sljedecaMenstruacija;
  final int danaDoMenstruacije; // negativno ako je procijenjeni početak prošao
  final int danCiklusa;
  final DateTime ovulacija;
  final DateTime plodniPocetak;
  final DateTime plodniKraj;
  final PlodniStatus plodniStatus;

  const DashboardPodaci._({
    required this.faza,
    required this.sljedecaMenstruacija,
    required this.danaDoMenstruacije,
    required this.danCiklusa,
    required this.ovulacija,
    required this.plodniPocetak,
    required this.plodniKraj,
    required this.plodniStatus,
  });

  /// Vraća null ako još nema nijednog ciklusa.
  static DashboardPodaci? izracunaj(
    List<Ciklus> ciklusi, {
    required int duzinaCiklusa,
    DateTime? danas,
  }) {
    if (ciklusi.isEmpty) return null;

    final dan = DatumPomocnik.samoDatum(danas ?? DateTime.now());

    final sljedeca = PredikcijaCiklusa.sljedecaMenstruacija(
      ciklusi,
      zadanaDuzina: duzinaCiklusa,
    )!;
    final ovulacija = PredikcijaCiklusa.datumOvulacije(
      ciklusi,
      zadanaDuzina: duzinaCiklusa,
    )!;
    final faza = PredikcijaCiklusa.trenutnaFaza(
      ciklusi,
      danas: dan,
      zadanaDuzina: duzinaCiklusa,
    );

    final zadnjiPocetak =
        ciklusi.map((c) => c.pocetak).reduce((a, b) => a.isAfter(b) ? a : b);

    final plodniPocetak =
        DatumPomocnik.dodajDane(ovulacija, -plodniDanaPrijeOvulacije);
    final plodniKraj =
        DatumPomocnik.dodajDane(ovulacija, plodniDanaPoslijeOvulacije);

    final PlodniStatus status;
    if (dan.isBefore(plodniPocetak)) {
      status = PlodniStatus.uskoro;
    } else if (dan.isAfter(plodniKraj)) {
      status = PlodniStatus.proslo;
    } else {
      status = PlodniStatus.utoku;
    }

    return DashboardPodaci._(
      faza: faza,
      sljedecaMenstruacija: sljedeca,
      danaDoMenstruacije: DatumPomocnik.razlikaUDanima(dan, sljedeca),
      danCiklusa: DatumPomocnik.razlikaUDanima(zadnjiPocetak, dan) + 1,
      ovulacija: ovulacija,
      plodniPocetak: plodniPocetak,
      plodniKraj: plodniKraj,
      plodniStatus: status,
    );
  }
}