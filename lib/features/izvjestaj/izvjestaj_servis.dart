import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../core/utils/datum_pomocnik.dart';
import '../../core/utils/predikcija_ciklusa.dart';
import '../../data/modeli/ciklus.dart';
import '../analitika/analitika_podaci.dart';

/// Pravi PDF izvještaj o ciklusima. Tekst je uvijek na bosanskom.
class IzvjestajServis {
  IzvjestajServis._();

  static final DateFormat _format = DateFormat('dd.MM.yyyy.');

  /// Font s našim slovima (č, ć, š, đ, ž) učitava se iz assets/fonts.
  static Future<({pw.Font osnovni, pw.Font podebljani})> ucitajFontove() async {
    final osnovni = pw.Font.ttf(
      await rootBundle.load('assets/fonts/DejaVuSans.ttf'),
    );
    final podebljani = pw.Font.ttf(
      await rootBundle.load('assets/fonts/DejaVuSans-Bold.ttf'),
    );
    return (osnovni: osnovni, podebljani: podebljani);
  }

  static Future<Uint8List> napravi({
    required String ime,
    required String email,
    required List<Ciklus> ciklusi,
    required int duzinaCiklusa,
    required pw.Font osnovni,
    required pw.Font podebljani,
    DateTime? danas,
  }) async {
    final dan = DatumPomocnik.samoDatum(danas ?? DateTime.now());
    final analitika = AnalitikaPodaci.izracunaj(ciklusi);
    final sljedeca = PredikcijaCiklusa.sljedecaMenstruacija(
      ciklusi,
      zadanaDuzina: duzinaCiklusa,
    );
    final ovulacija = PredikcijaCiklusa.datumOvulacije(
      ciklusi,
      zadanaDuzina: duzinaCiklusa,
    );

    final dokument = pw.Document(
      title: 'Luna - izvještaj o ciklusu',
      author: ime,
    );

    dokument.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          theme: pw.ThemeData.withFont(base: osnovni, bold: podebljani),
        ),
        footer: (kontekst) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            'Stranica ${kontekst.pageNumber} od ${kontekst.pagesCount}',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
        ),
        build: (kontekst) => [
          pw.Text(
            'Luna - izvještaj o menstrualnom ciklusu',
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            'Datum izvještaja: ${_format.format(dan)}',
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 16),
          _sekcija('Podaci o pacijentici'),
          _red('Ime i prezime', ime),
          _red('Email', email),
          pw.SizedBox(height: 14),
          _sekcija('Sažetak'),
          ..._sazetak(analitika, duzinaCiklusa),
          if (sljedeca != null)
            _red('Sljedeća menstruacija (procjena)', _format.format(sljedeca)),
          if (ovulacija != null)
            _red('Ovulacija u ovom ciklusu (procjena)', _format.format(ovulacija)),
          pw.SizedBox(height: 14),
          _sekcija('Historija ciklusa'),
          _tabela(ciklusi),
          pw.SizedBox(height: 20),
          pw.Text(
            'Napomena: dužine ciklusa, ovulacija i sljedeća menstruacija su '
            'procjene izračunate iz unosa korisnice u aplikaciji Luna. '
            'Izvještaj nije medicinska dijagnoza.',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
        ],
      ),
    );

    return dokument.save();
  }

  static pw.Widget _sekcija(String naslov) => pw.Container(
        margin: const pw.EdgeInsets.only(bottom: 6),
        padding: const pw.EdgeInsets.only(bottom: 3),
        decoration: const pw.BoxDecoration(
          border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey500)),
        ),
        width: double.infinity,
        child: pw.Text(
          naslov,
          style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
        ),
      );

  static pw.Widget _red(String oznaka, String vrijednost) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 2),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.SizedBox(
              width: 210,
              child: pw.Text(
                oznaka,
                style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey800),
              ),
            ),
            pw.Expanded(
              child: pw.Text(
                vrijednost,
                style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
              ),
            ),
          ],
        ),
      );

  static List<pw.Widget> _sazetak(AnalitikaPodaci a, int zadanaDuzina) {
    if (!a.imaPodataka) {
      return [
        _red('Statistika ciklusa', 'nema dovoljno podataka (potrebna su bar dva početka)'),
        _red('Zadana dužina ciklusa', '$zadanaDuzina dana'),
      ];
    }

    final trajanje = a.prosjecnoTrajanje;
    final String pravilnost;
    if (a.duzine.length < 2) {
      pravilnost = 'nema dovoljno podataka';
    } else if (a.imaOdstupanja) {
      pravilnost = 'primijećena odstupanja (raspon ${a.raspon} dana)';
    } else {
      pravilnost = 'prilično redovni ciklusi (raspon ${a.raspon} dana)';
    }

    return [
      _red('Broj zabilježenih ciklusa', '${a.duzine.length + 1}'),
      _red('Prosječna dužina ciklusa', '${a.prosjecnaDuzina!.toStringAsFixed(1)} dana'),
      _red('Najkraći / najduži ciklus', '${a.najkraci} / ${a.najduzi} dana'),
      if (trajanje != null)
        _red('Prosječno trajanje menstruacije', '${trajanje.toStringAsFixed(1)} dana'),
      _red('Pravilnost', pravilnost),
    ];
  }

  static pw.Widget _tabela(List<Ciklus> ciklusi) {
    // Najnoviji ciklus je prvi red.
    final poredani = [...ciklusi]..sort((a, b) => b.pocetak.compareTo(a.pocetak));

    final redovi = <List<String>>[];
    for (var i = 0; i < poredani.length; i++) {
      final ciklus = poredani[i];
      final kraj = ciklus.kraj;

      final trajanje = kraj == null
          ? 'u toku'
          : '${DatumPomocnik.razlikaUDanima(ciklus.pocetak, kraj) + 1}';
      final duzina = i == 0
          ? '-'
          : '${DatumPomocnik.razlikaUDanima(ciklus.pocetak, poredani[i - 1].pocetak)}';

      redovi.add([
        _format.format(ciklus.pocetak),
        kraj == null ? '-' : _format.format(kraj),
        trajanje,
        duzina,
      ]);
    }

    return pw.TableHelper.fromTextArray(
      headers: ['Početak', 'Kraj', 'Trajanje (dana)', 'Dužina ciklusa (dana)'],
      data: redovi,
      headerStyle: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
      cellStyle: const pw.TextStyle(fontSize: 10),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
      cellAlignment: pw.Alignment.centerLeft,
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
    );
  }
}