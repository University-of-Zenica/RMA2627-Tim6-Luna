import '../../data/modeli/ciklus.dart';
import '../../data/modeli/faza_ciklusa.dart';
import 'datum_pomocnik.dart';
import '../../data/modeli/plodni_prozor.dart';

/// Čista logika predikcije (bez baze), pa je lako testirati.
/// Sve je PROCJENA zasnovana na prosjeku prethodnih ciklusa.
class PredikcijaCiklusa {
  PredikcijaCiklusa._();

  static const int zadanaDuzinaCiklusa = 28;
  static const int zadanoTrajanjeMenstruacije = 5;
  static const int lutealnaFazaDana = 14; // ovulacija je ~14 dana prije menstruacije
  static const int minIntervala = 3; // najmanje toliko razmaka za prosjek
  static const int maxIntervala = 6; // gledamo samo posljednjih 6
  static const int minDuzina = 15; // kraći razmak se ignoriše
  static const int maxDuzina = 60; // duži razmak se ignoriše
  static const int danaPrijeOvulacije = 5; // početak plodnog prozora
  static const int danaPoslijeOvulacije = 1; // kraj plodnog prozora

  static List<Ciklus> _poredaniPoPocetku(List<Ciklus> ciklusi) {
    final kopija = [...ciklusi];
    kopija.sort((a, b) => a.pocetak.compareTo(b.pocetak));
    return kopija;
  }

    /// Računa prosječnu dužinu ciklusa u danima kao razmak između početaka
    /// uzastopnih menstruacija.
    ///
    /// Zanemaruje izuzetke kraće od [minDuzina] ili duže od [maxDuzina] dana.
    /// Ako ima manje od [minIntervala] ispravnih razmaka, vraća [zadana].
    /// U obzir uzima najviše posljednjih [maxIntervala] razmaka.
  static int prosjecnaDuzinaCiklusa(
    List<Ciklus> ciklusi, {
    int zadana = zadanaDuzinaCiklusa,
  }) {
    final poredani = _poredaniPoPocetku(ciklusi);
    final duzine = <int>[];
    for (var i = 1; i < poredani.length; i++) {
      final duzina = DatumPomocnik.razlikaUDanima(
        poredani[i - 1].pocetak,
        poredani[i].pocetak,
      );
      if (duzina >= minDuzina && duzina <= maxDuzina) duzine.add(duzina);
    }
    if (duzine.length < minIntervala) return zadana;

    final posljednje = duzine.length > maxIntervala
        ? duzine.sublist(duzine.length - maxIntervala)
        : duzine;
    final zbir = posljednje.reduce((a, b) => a + b);
    return (zbir / posljednje.length).round();
  }

  /// Prosječno trajanje menstruacije iz završenih ciklusa.
  static int prosjecnoTrajanjeMenstruacije(
    List<Ciklus> ciklusi, {
    int zadano = zadanoTrajanjeMenstruacije,
  }) {
    final poredani = _poredaniPoPocetku(ciklusi);
    final trajanja = <int>[];
    for (final ciklus in poredani) {
      if (ciklus.kraj == null) continue;
      final trajanje =
          DatumPomocnik.razlikaUDanima(ciklus.pocetak, ciklus.kraj!) + 1;
      if (trajanje >= 1 && trajanje <= 15) trajanja.add(trajanje);
    }
    if (trajanja.isEmpty) return zadano;

    final posljednja = trajanja.length > maxIntervala
        ? trajanja.sublist(trajanja.length - maxIntervala)
        : trajanja;
    final zbir = posljednja.reduce((a, b) => a + b);
    return (zbir / posljednja.length).round();
  }

  /// Procijenjeni prvi dan sljedeće menstruacije, ili null ako nema podataka.
  static DateTime? sljedecaMenstruacija(
    List<Ciklus> ciklusi, {
    int zadanaDuzina = zadanaDuzinaCiklusa,
  }) {
    if (ciklusi.isEmpty) return null;
    final zadnji = _poredaniPoPocetku(ciklusi).last;
    final duzina = prosjecnaDuzinaCiklusa(ciklusi, zadana: zadanaDuzina);
    return DatumPomocnik.dodajDane(zadnji.pocetak, duzina);
  }

  /// Procijenjeni dan ovulacije u trenutnom ciklusu, ili null ako nema podataka.
  static DateTime? datumOvulacije(
    List<Ciklus> ciklusi, {
    int zadanaDuzina = zadanaDuzinaCiklusa,
  }) {
    final sljedeca = sljedecaMenstruacija(ciklusi, zadanaDuzina: zadanaDuzina);
    if (sljedeca == null) return null;
    return DatumPomocnik.dodajDane(sljedeca, -lutealnaFazaDana);
  }

  /// Svi predviđeni dani menstruacije za narednih [brojCiklusa] ciklusa.
  static Set<DateTime> predvidjeniDani(
    List<Ciklus> ciklusi, {
    int brojCiklusa = 3,
    int zadanaDuzina = zadanaDuzinaCiklusa,
    int zadanoTrajanje = zadanoTrajanjeMenstruacije,
  }) {
    final dani = <DateTime>{};
    if (ciklusi.isEmpty) return dani;

    final zadnji = _poredaniPoPocetku(ciklusi).last;
    final duzina = prosjecnaDuzinaCiklusa(ciklusi, zadana: zadanaDuzina);
    final trajanje =
        prosjecnoTrajanjeMenstruacije(ciklusi, zadano: zadanoTrajanje);

    for (var i = 1; i <= brojCiklusa; i++) {
      final pocetak = DatumPomocnik.dodajDane(zadnji.pocetak, duzina * i);
      for (var d = 0; d < trajanje; d++) {
        dani.add(DatumPomocnik.dodajDane(pocetak, d));
      }
    }
    return dani;
  }

  /// Faza ciklusa za dati dan (zadano: danas), ili null ako nema podataka.
  static FazaCiklusa? trenutnaFaza(
    List<Ciklus> ciklusi, {
    DateTime? danas,
    int zadanaDuzina = zadanaDuzinaCiklusa,
  }) {
    if (ciklusi.isEmpty) return null;
    final dan = DatumPomocnik.samoDatum(danas ?? DateTime.now());
    final zadnji = _poredaniPoPocetku(ciklusi).last;

    if (dan.isBefore(zadnji.pocetak)) return null;

    // Menstruacija traje dok nije označen kraj.
    if (zadnji.kraj == null || !dan.isAfter(zadnji.kraj!)) {
      return FazaCiklusa.menstrualna;
    }

    final duzina = prosjecnaDuzinaCiklusa(ciklusi, zadana: zadanaDuzina);
    final ovulacija = DatumPomocnik.dodajDane(
      zadnji.pocetak,
      duzina - lutealnaFazaDana,
    );

    if (dan.isBefore(ovulacija)) return FazaCiklusa.folikularna;
    if (DatumPomocnik.razlikaUDanima(dan, ovulacija) == 0) {
      return FazaCiklusa.ovulacija;
    }
    return FazaCiklusa.lutealna;
  }
    /// Plodni prozori za tekući i naredne cikluse ([brojCiklusa] ukupno).
  static List<PlodniProzor> plodniProzori(
    List<Ciklus> ciklusi, {
    int brojCiklusa = 3,
    int zadanaDuzina = zadanaDuzinaCiklusa,
  }) {
    if (ciklusi.isEmpty) return [];

    final zadnji = _poredaniPoPocetku(ciklusi).last;
    final duzina = prosjecnaDuzinaCiklusa(ciklusi, zadana: zadanaDuzina);
    final prozori = <PlodniProzor>[];

    for (var i = 0; i < brojCiklusa; i++) {
      // Sljedeća menstruacija tog ciklusa, pa ovulacija 14 dana prije nje.
      final sljedeca =
          DatumPomocnik.dodajDane(zadnji.pocetak, duzina * (i + 1));
      final ovulacija = DatumPomocnik.dodajDane(sljedeca, -lutealnaFazaDana);
      prozori.add(PlodniProzor(
        pocetak: DatumPomocnik.dodajDane(ovulacija, -danaPrijeOvulacije),
        ovulacija: ovulacija,
        kraj: DatumPomocnik.dodajDane(ovulacija, danaPoslijeOvulacije),
      ));
    }
    return prozori;
  }

  /// Prvi plodni prozor koji još nije završio (od [danas]), ili null.
  static PlodniProzor? sljedeciPlodniProzor(
    List<Ciklus> ciklusi, {
    DateTime? danas,
    int zadanaDuzina = zadanaDuzinaCiklusa,
  }) {
    final dan = DatumPomocnik.samoDatum(danas ?? DateTime.now());
    for (final prozor
        in plodniProzori(ciklusi, zadanaDuzina: zadanaDuzina)) {
      if (!prozor.kraj.isBefore(dan)) return prozor;
    }
    return null;
  }
}