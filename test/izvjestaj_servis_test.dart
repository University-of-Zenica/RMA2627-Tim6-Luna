import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:luna/data/modeli/ciklus.dart';
import 'package:luna/features/izvjestaj/izvjestaj_servis.dart';
import 'package:pdf/widgets.dart' as pw;

pw.Font _font(String putanja) {
  final bajtovi = File(putanja).readAsBytesSync();
  return pw.Font.ttf(bajtovi.buffer.asByteData());
}

Future<List<int>> _napravi(List<Ciklus> ciklusi) {
  return IzvjestajServis.napravi(
    ime: 'Žana Čolić',
    email: 'test@luna.ba',
    ciklusi: ciklusi,
    duzinaCiklusa: 28,
    osnovni: _font('assets/fonts/DejaVuSans.ttf'),
    podebljani: _font('assets/fonts/DejaVuSans-Bold.ttf'),
    danas: DateTime(2026, 12, 1),
  );
}

void main() {
  test('Izvještaj s ciklusima je ispravan PDF', () async {
    final pdf = await _napravi([
      Ciklus(pocetak: DateTime(2026, 10, 1), kraj: DateTime(2026, 10, 5)),
      Ciklus(pocetak: DateTime(2026, 10, 29), kraj: DateTime(2026, 11, 2)),
      Ciklus(pocetak: DateTime(2026, 11, 27)),
    ]);

    expect(pdf.length, greaterThan(1000));
    expect(String.fromCharCodes(pdf.sublist(0, 5)), '%PDF-');
  });

  test('Izvještaj bez ciklusa se također napravi', () async {
    final pdf = await _napravi([]);

    expect(String.fromCharCodes(pdf.sublist(0, 5)), '%PDF-');
  });
}