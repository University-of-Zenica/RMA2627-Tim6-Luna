import '../../core/utils/datum_pomocnik.dart';

/// Bazalna tjelesna temperatura za jedan dan (°C).
class Temperatura {
  final int? id;
  final DateTime datum;
  final double vrijednost;

  const Temperatura({this.id, required this.datum, required this.vrijednost});

  Map<String, Object?> uMapu() => {
        if (id != null) 'id': id,
        'datum': DatumPomocnik.uTekst(datum),
        'vrijednost': vrijednost,
      };

  factory Temperatura.izMape(Map<String, Object?> mapa) => Temperatura(
        id: mapa['id'] as int?,
        datum: DatumPomocnik.izTeksta(mapa['datum'] as String),
        vrijednost: (mapa['vrijednost'] as num).toDouble(),
      );
}