import '../../core/utils/datum_pomocnik.dart';

/// Simptomi i raspoloženje za jedan dan.
class DnevniUnos {
  final int? id;
  final DateTime datum;
  final int? bol;
  final int? grcevi;
  final int? pms;
  final String? raspolozenje;
  final int? energija;
  final double? san; // sati sna
  final String? biljeska;

  const DnevniUnos({
    this.id,
    required this.datum,
    this.bol,
    this.grcevi,
    this.pms,
    this.raspolozenje,
    this.energija,
    this.san,
    this.biljeska,
  });

  Map<String, Object?> uMapu() => {
        if (id != null) 'id': id,
        'datum': DatumPomocnik.uTekst(datum),
        'bol': bol,
        'grcevi': grcevi,
        'pms': pms,
        'raspolozenje': raspolozenje,
        'energija': energija,
        'san': san,
        'biljeska': biljeska,
      };

  factory DnevniUnos.izMape(Map<String, Object?> mapa) => DnevniUnos(
        id: mapa['id'] as int?,
        datum: DatumPomocnik.izTeksta(mapa['datum'] as String),
        bol: mapa['bol'] as int?,
        grcevi: mapa['grcevi'] as int?,
        pms: mapa['pms'] as int?,
        raspolozenje: mapa['raspolozenje'] as String?,
        energija: mapa['energija'] as int?,
        san: (mapa['san'] as num?)?.toDouble(),
        biljeska: mapa['biljeska'] as String?,
      );
}