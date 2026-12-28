class Korisnik {
  final int id;
  final String ime;
  final String email;

  const Korisnik({required this.id, required this.ime, required this.email});

  factory Korisnik.izJsona(Map<String, dynamic> json) => Korisnik(
        id: json['id'] as int,
        ime: json['ime'] as String,
        email: json['email'] as String,
      );

  Map<String, dynamic> uJson() => {'id': id, 'ime': ime, 'email': email};
}