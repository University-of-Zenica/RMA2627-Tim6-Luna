import 'package:flutter_test/flutter_test.dart';
import 'package:luna/core/postavke_provider.dart';
import 'package:luna/core/prevodi.dart';

void main() {
  test('Prevodi vraćaju tekst na odabranom jeziku', () {
    expect(Prevodi.dohvati(LunaJezik.bosanski, 'zapocni'), 'Započni');
    expect(Prevodi.dohvati(LunaJezik.engleski, 'zapocni'), 'Get started');
  });

  test('Nepoznat ključ vraća sam ključ', () {
    expect(Prevodi.dohvati(LunaJezik.engleski, 'nepostojeci'), 'nepostojeci');
  });
}