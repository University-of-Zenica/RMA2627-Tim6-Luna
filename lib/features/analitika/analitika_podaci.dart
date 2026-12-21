import '../../core/utils/datum_pomocnik.dart';
import '../../data/modeli/ciklus.dart';

/// Statistika ciklusa. Čista logika bez baze i ekrana, pa se lako testira.
class AnalitikaPodaci {
  static const int pragRaspona = 7; // razlika najduži-najkraći veća od ovoga
  static const int kratakCiklus = 21;
  static const int dugCiklus = 35;

  /// Dužine ciklusa (razmak između početaka), najstariji prvi.
  final List<int> duzine;

  /// Trajanja završenih menstruacija, najstarija prva.
  final List<int> trajanja;

  const AnalitikaPodaci._(this.duzine, this.trajanja);

  factory AnalitikaPodaci.izracunaj(List<Ciklus> ciklusi) {
    final poredani = [...ciklusi]
      ..sort((a, b) => a.pocetak.compareTo(b.pocetak));

    final duzine = <int>[];
    for (var i = 1; i < poredani.length; i++) {
      duzine.add(DatumPomocnik.razlikaUDanima(
        poredani[i - 1].pocetak,
        poredani[i].pocetak,
      ));
    }

    final trajanja = <int>[];
    for (final ciklus in poredani) {
      if (ciklus.kraj == null) continue;
      trajanja.add(
        DatumPomocnik.razlikaUDanima(ciklus.pocetak, ciklus.kraj!) + 1,
      );
    }

    return AnalitikaPodaci._(duzine, trajanja);
  }

  bool get imaPodataka => duzine.isNotEmpty;

  double? get prosjecnaDuzina => duzine.isEmpty
      ? null
      : duzine.reduce((a, b) => a + b) / duzine.length;

  int? get najkraci => duzine.isEmpty ? null : duzine.reduce(_manji);
  int? get najduzi => duzine.isEmpty ? null : duzine.reduce(_veci);
  int? get raspon => imaPodataka ? najduzi! - najkraci! : null;

  double? get prosjecnoTrajanje => trajanja.isEmpty
      ? null
      : trajanja.reduce((a, b) => a + b) / trajanja.length;

  /// Nepravilnost se ocjenjuje tek kad ima bar dva razmaka (tri menstruacije).
  bool get imaOdstupanja =>
      duzine.length >= 2 &&
      (raspon! > pragRaspona ||
          najkraci! < kratakCiklus ||
          najduzi! > dugCiklus);

  static int _manji(int a, int b) => a < b ? a : b;
  static int _veci(int a, int b) => a > b ? a : b;
}