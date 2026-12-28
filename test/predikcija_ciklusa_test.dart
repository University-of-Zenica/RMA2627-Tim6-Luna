import 'package:flutter_test/flutter_test.dart';
import 'package:luna/core/utils/datum_pomocnik.dart';
import 'package:luna/core/utils/predikcija_ciklusa.dart';
import 'package:luna/data/modeli/ciklus.dart';
import 'package:luna/data/modeli/faza_ciklusa.dart';

Ciklus _ciklus(DateTime pocetak, [DateTime? kraj]) =>
    Ciklus(pocetak: pocetak, kraj: kraj);

void main() {
  // Četiri početka s razmacima 28, 30 i 29 dana (prosjek 29).
  final cetiriCiklusa = [
    _ciklus(DateTime(2027, 1, 1)),
    _ciklus(DateTime(2027, 1, 29)),
    _ciklus(DateTime(2027, 2, 28)),
    _ciklus(DateTime(2027, 3, 29)),
  ];

  group('prosjecnaDuzinaCiklusa', () {
    test('bez ciklusa vraća zadanu vrijednost', () {
      expect(PredikcijaCiklusa.prosjecnaDuzinaCiklusa([], zadana: 30), 30);
    });

    test('s manje od 3 razmaka vraća zadanu vrijednost', () {
      final ciklusi = [
        _ciklus(DateTime(2027, 1, 1)),
        _ciklus(DateTime(2027, 1, 29)),
      ];
      expect(PredikcijaCiklusa.prosjecnaDuzinaCiklusa(ciklusi, zadana: 30), 30);
    });

    test('računa prosjek razmaka (28, 30, 29 = 29)', () {
      expect(PredikcijaCiklusa.prosjecnaDuzinaCiklusa(cetiriCiklusa), 29);
    });

    test('ignoriše nerealno dug razmak', () {
      final ciklusi = [
        _ciklus(DateTime(2027, 1, 1)),
        _ciklus(DateTime(2027, 1, 29)),
        _ciklus(DateTime(2027, 2, 26)),
        _ciklus(DateTime(2027, 3, 26)),
        _ciklus(DateTime(2027, 6, 1)), // 67 dana: ignoriše se
      ];
      expect(PredikcijaCiklusa.prosjecnaDuzinaCiklusa(ciklusi, zadana: 30), 28);
    });

    test('ne zavisi od redoslijeda liste', () {
      final obrnuto = cetiriCiklusa.reversed.toList();
      expect(PredikcijaCiklusa.prosjecnaDuzinaCiklusa(obrnuto), 29);
    });
  });

  group('sljedecaMenstruacija', () {
    test('bez ciklusa vraća null', () {
      expect(PredikcijaCiklusa.sljedecaMenstruacija([]), isNull);
    });

    test('koristi zadanu dužinu kad nema dovoljno podataka', () {
      final ciklusi = [_ciklus(DateTime(2026, 12, 1))];
      expect(
        PredikcijaCiklusa.sljedecaMenstruacija(ciklusi),
        DateTime(2026, 12, 29),
      );
    });

    test('koristi prosjek kad ima dovoljno podataka', () {
      expect(
        PredikcijaCiklusa.sljedecaMenstruacija(cetiriCiklusa),
        DateTime(2027, 4, 27),
      );
    });
  });

  group('trenutnaFaza', () {
    final ciklusi = [_ciklus(DateTime(2026, 12, 1), DateTime(2026, 12, 5))];

    FazaCiklusa? faza(DateTime dan) =>
        PredikcijaCiklusa.trenutnaFaza(ciklusi, danas: dan);

    test('bez ciklusa vraća null', () {
      expect(PredikcijaCiklusa.trenutnaFaza([]), isNull);
    });

    test('menstrualna tokom menstruacije', () {
      expect(faza(DateTime(2026, 12, 3)), FazaCiklusa.menstrualna);
    });

    test('folikularna nakon menstruacije, prije ovulacije', () {
      expect(faza(DateTime(2026, 12, 10)), FazaCiklusa.folikularna);
    });

    test('ovulacija 14 dana prije sljedeće menstruacije', () {
      // Sljedeća menstruacija 29.12., ovulacija 15.12.
      expect(faza(DateTime(2026, 12, 15)), FazaCiklusa.ovulacija);
    });

    test('lutealna nakon ovulacije', () {
      expect(faza(DateTime(2026, 12, 20)), FazaCiklusa.lutealna);
    });

    test('menstrualna dok kraj nije označen', () {
      final uToku = [_ciklus(DateTime(2026, 12, 1))];
      expect(
        PredikcijaCiklusa.trenutnaFaza(uToku, danas: DateTime(2026, 12, 8)),
        FazaCiklusa.menstrualna,
      );
    });
  });

  group('predvidjeniDani', () {
    test('vraća dane predviđene menstruacije', () {
      final dani = PredikcijaCiklusa.predvidjeniDani(
        [_ciklus(DateTime(2026, 12, 1))],
        brojCiklusa: 1,
      );
      expect(dani.length, 5);
      expect(dani.contains(DateTime(2026, 12, 29)), isTrue);
      expect(dani.contains(DateTime(2027, 1, 2)), isTrue);
      expect(dani.contains(DateTime(2027, 1, 3)), isFalse);
    });
  });

  group('plodniProzori', () {
    final jedan = [_ciklus(DateTime(2026, 12, 1))];

    test('bez ciklusa vraća praznu listu', () {
      expect(PredikcijaCiklusa.plodniProzori([]), isEmpty);
    });

    test('ovulacija 14 dana prije sljedeće menstruacije', () {
      final prozor = PredikcijaCiklusa.plodniProzori(jedan).first;
      expect(prozor.ovulacija, DateTime(2026, 12, 15));
    });

    test('prozor je od -5 do +1 dan oko ovulacije', () {
      final prozor = PredikcijaCiklusa.plodniProzori(jedan).first;
      expect(prozor.pocetak, DateTime(2026, 12, 10));
      expect(prozor.kraj, DateTime(2026, 12, 16));
      expect(prozor.sadrzi(DateTime(2026, 12, 9)), isFalse);
      expect(prozor.sadrzi(DateTime(2026, 12, 10)), isTrue);
      expect(prozor.sadrzi(DateTime(2026, 12, 16)), isTrue);
      expect(prozor.sadrzi(DateTime(2026, 12, 17)), isFalse);
    });

    test('drugi ciklus je pomaknut za dužinu ciklusa', () {
      final prozori = PredikcijaCiklusa.plodniProzori(jedan);
      expect(prozori[1].ovulacija, DateTime(2027, 1, 12));
    });

    test('sljedeciPlodniProzor preskače prozor koji je prošao', () {
      final prozor = PredikcijaCiklusa.sljedeciPlodniProzor(
        jedan,
        danas: DateTime(2026, 12, 20),
      );
      expect(prozor!.ovulacija, DateTime(2027, 1, 12));
    });
  });

  group('DatumPomocnik', () {
    test('razlikaUDanima je tačna i preko promjene ljetnog vremena', () {
      expect(
        DatumPomocnik.razlikaUDanima(DateTime(2026, 10, 24), DateTime(2026, 10, 26)),
        2,
      );
      expect(
        DatumPomocnik.razlikaUDanima(DateTime(2026, 3, 28), DateTime(2026, 3, 30)),
        2,
      );
    });
  });
}