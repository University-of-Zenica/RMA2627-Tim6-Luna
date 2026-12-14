import '../../core/utils/datum_pomocnik.dart';

/// Jedna menstruacija: od prvog do posljednjeg dana krvarenja.
class Ciklus {
  final int? id; // null dok se ne spremi u bazu
  final DateTime pocetak;
  final DateTime? kraj; // null dok menstruacija traje

  const Ciklus({this.id, required this.pocetak, this.kraj});

  bool get jeUToku => kraj == null;

  Ciklus sKrajem(DateTime noviKraj) =>
      Ciklus(id: id, pocetak: pocetak, kraj: noviKraj);

  Map<String, Object?> uMapu() => {
        if (id != null) 'id': id,
        'pocetak': DatumPomocnik.uTekst(pocetak),
        'kraj': kraj == null ? null : DatumPomocnik.uTekst(kraj!),
      };

  factory Ciklus.izMape(Map<String, Object?> mapa) => Ciklus(
        id: mapa['id'] as int?,
        pocetak: DatumPomocnik.izTeksta(mapa['pocetak'] as String),
        kraj: mapa['kraj'] == null
            ? null
            : DatumPomocnik.izTeksta(mapa['kraj'] as String),
      );
}