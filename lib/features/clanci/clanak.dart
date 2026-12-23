class Clanak {
  final int id;
  final String naslov;
  final String faza;
  final String kategorija;
  final String sadrzaj;
  final int vrijemeCitanja;

  const Clanak({
    required this.id,
    required this.naslov,
    required this.faza,
    required this.kategorija,
    required this.sadrzaj,
    required this.vrijemeCitanja,
  });

  factory Clanak.fromJson(Map<String, dynamic> json) {
    return Clanak(
      id: json['id'] as int,
      naslov: json['naslov'] as String,
      faza: json['faza'] as String,
      kategorija: json['kategorija'] as String,
      sadrzaj: json['sadrzaj'] as String,
      vrijemeCitanja: (json['vrijeme_citanja'] as num?)?.toInt() ?? 3,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'naslov': naslov,
      'faza': faza,
      'kategorija': kategorija,
      'sadrzaj': sadrzaj,
      'vrijeme_citanja': vrijemeCitanja,
    };
  }
}