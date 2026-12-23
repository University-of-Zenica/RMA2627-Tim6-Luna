import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../../core/obavijesti_servis.dart';
import 'podsjetnik_model.dart';
import 'podsjetnici_repozitorij.dart';

class PodsjetniciProvider extends ChangeNotifier {
  final PodsjetniciRepozitorij _repo = PodsjetniciRepozitorij();

  List<Podsjetnik> _podsjetnici = [];
  bool _ucitavanje = false;

  List<Podsjetnik> get podsjetnici => List.unmodifiable(_podsjetnici);
  bool get ucitavanje => _ucitavanje;

  // Odmak za ID obavijesti da se ne sudara sa fiksnim ID-jevima (1001-1004, 9999)
  int _notifikacijaId(int podsjetnikId) => 2000 + podsjetnikId;

  DateTimeComponents? _mapirajPonavljanje(String ponavljanje) {
    switch (ponavljanje) {
      case 'dnevno':
        return DateTimeComponents.time;
      case 'sedmicno':
        return DateTimeComponents.dayOfWeekAndTime;
      case 'mjesecno':
        return DateTimeComponents.dayOfMonthAndTime;
      default:
        return null;
    }
  }

  Future<void> ucitaj() async {
    _ucitavanje = true;
    notifyListeners();
    try {
      _podsjetnici = await _repo.dohvatiSve();
    } finally {
      _ucitavanje = false;
      notifyListeners();
    }
  }

  Future<void> dodaj(Podsjetnik podsjetnik) async {
    final noviId = await _repo.dodaj(podsjetnik);
    final spremljeni = podsjetnik.copyWith(id: noviId);
    _podsjetnici.add(spremljeni);
    _podsjetnici.sort((a, b) => a.datumVrijeme.compareTo(b.datumVrijeme));
    notifyListeners();

    if (spremljeni.aktivan) {
      await _zakaziObavijest(spremljeni);
    }
  }

  Future<void> promijeniStatus(Podsjetnik podsjetnik, bool aktivan) async {
    if (podsjetnik.id == null) return;
    final azurirani = podsjetnik.copyWith(aktivan: aktivan);
    await _repo.azuriraj(azurirani);

    final index = _podsjetnici.indexWhere((p) => p.id == podsjetnik.id);
    if (index != -1) {
      _podsjetnici[index] = azurirani;
      notifyListeners();
    }

    if (aktivan) {
      await _zakaziObavijest(azurirani);
    } else {
      await ObavijestiServis.instanca.otkazi(_notifikacijaId(podsjetnik.id!));
    }
  }

  Future<void> obrisi(Podsjetnik podsjetnik) async {
    if (podsjetnik.id == null) return;
    await _repo.obrisi(podsjetnik.id!);
    _podsjetnici.removeWhere((p) => p.id == podsjetnik.id);
    notifyListeners();
    await ObavijestiServis.instanca.otkazi(_notifikacijaId(podsjetnik.id!));
  }

  Future<void> _zakaziObavijest(Podsjetnik p) async {
    if (p.id == null) return;
    await ObavijestiServis.instanca.zatraziDozvolu();
    await ObavijestiServis.instanca.zakazi(
      id: _notifikacijaId(p.id!),
      naslov: 'Luna — ${p.naslov}',
      tijelo: 'Podsjetnik (${p.tip})',
      datumVrijeme: p.datumVrijeme,
      ponavljanje: _mapirajPonavljanje(p.ponavljanje),
    );
  }
}