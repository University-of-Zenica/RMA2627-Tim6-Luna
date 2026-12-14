import '../../core/utils/datum_pomocnik.dart';

/// Rezultat ovulacijskog testa (LH test) za određeni dan.
class OvulacijskiTest {
  static const String pozitivan = 'pozitivan';
  static const String negativan = 'negativan';

  final int? id;
  final DateTime datum;
  final String rezultat; // pozitivan ili negativan

  const OvulacijskiTest({this.id, required this.datum, required this.rezultat});

  bool get jePozitivan => rezultat == pozitivan;

  Map<String, Object?> uMapu() => {
        if (id != null) 'id': id,
        'datum': DatumPomocnik.uTekst(datum),
        'rezultat': rezultat,
      };

  factory OvulacijskiTest.izMape(Map<String, Object?> mapa) => OvulacijskiTest(
        id: mapa['id'] as int?,
        datum: DatumPomocnik.izTeksta(mapa['datum'] as String),
        rezultat: mapa['rezultat'] as String,
      );
}