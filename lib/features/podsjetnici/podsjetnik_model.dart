class Podsjetnik {
  final int? id;
  final String tip; // terapija | kontracepcija | pregled
  final String naslov;
  final DateTime datumVrijeme;
  final String ponavljanje; // nema | dnevno | sedmicno | mjesecno
  final bool aktivan;

  const Podsjetnik({
    this.id,
    required this.tip,
    required this.naslov,
    required this.datumVrijeme,
    required this.ponavljanje,
    this.aktivan = true,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'tip': tip,
      'naslov': naslov,
      'datum_vrijeme': datumVrijeme.toIso8601String(),
      'ponavljanje': ponavljanje,
      'aktivan': aktivan ? 1 : 0,
    };
  }

  factory Podsjetnik.fromMap(Map<String, dynamic> map) {
    return Podsjetnik(
      id: map['id'] as int?,
      tip: map['tip'] as String? ?? 'terapija',
      naslov: map['naslov'] as String? ?? '',
      datumVrijeme: DateTime.tryParse(map['datum_vrijeme'] as String? ?? '') ??
          DateTime.now(),
      ponavljanje: map['ponavljanje'] as String? ?? 'nema',
      aktivan: (map['aktivan'] as int? ?? 1) == 1,
    );
  }

  Podsjetnik copyWith({
    int? id,
    String? tip,
    String? naslov,
    DateTime? datumVrijeme,
    String? ponavljanje,
    bool? aktivan,
  }) {
    return Podsjetnik(
      id: id ?? this.id,
      tip: tip ?? this.tip,
      naslov: naslov ?? this.naslov,
      datumVrijeme: datumVrijeme ?? this.datumVrijeme,
      ponavljanje: ponavljanje ?? this.ponavljanje,
      aktivan: aktivan ?? this.aktivan,
    );
  }
}