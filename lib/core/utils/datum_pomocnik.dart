import 'package:intl/intl.dart';

/// Pretvaranje datuma između DateTime (u kodu) i teksta (u bazi).
class DatumPomocnik {
  DatumPomocnik._();

  static final DateFormat _format = DateFormat('yyyy-MM-dd');

  /// DateTime -> "2026-12-14"
  static String uTekst(DateTime datum) => _format.format(datum);

  /// "2026-12-14" -> DateTime
  static DateTime izTeksta(String tekst) => DateTime.parse(tekst);

  /// Odsijeca sate i minute, ostaje samo datum (ponoć).
  static DateTime samoDatum(DateTime datum) =>
      DateTime(datum.year, datum.month, datum.day);
}