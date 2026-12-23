import 'package:flutter_test/flutter_test.dart';
import 'package:luna/core/utils/temperatura_validacija.dart';

void main() {
  group('parsiraj', () {
    test('prihvata zarez', () {
      expect(TemperaturaValidacija.parsiraj('36,45'), 36.45);
    });

    test('prihvata tačku i razmake', () {
      expect(TemperaturaValidacija.parsiraj(' 36.45 '), 36.45);
    });

    test('tekst nije broj', () {
      expect(TemperaturaValidacija.parsiraj('abc'), isNull);
    });

    test('odbija NaN i beskonačno', () {
      expect(TemperaturaValidacija.parsiraj('NaN'), isNull);
      expect(TemperaturaValidacija.parsiraj('Infinity'), isNull);
    });
  });

  group('provjeri', () {
    test('ispravna temperatura nema grešku', () {
      expect(TemperaturaValidacija.provjeri('36,6'), isNull);
    });

    test('granice su dozvoljene', () {
      expect(TemperaturaValidacija.provjeri('35,0'), isNull);
      expect(TemperaturaValidacija.provjeri('38,5'), isNull);
    });

    test('prazno polje daje grešku', () {
      expect(TemperaturaValidacija.provjeri(''), isNotNull);
      expect(TemperaturaValidacija.provjeri('   '), isNotNull);
    });

    test('van granica daje grešku', () {
      expect(TemperaturaValidacija.provjeri('34,9'), isNotNull);
      expect(TemperaturaValidacija.provjeri('38,6'), isNotNull);
    });

    test('tekst daje grešku', () {
      expect(TemperaturaValidacija.provjeri('abc'), isNotNull);
    });
  });
}