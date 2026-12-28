import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/repozitoriji/ciklus_repozitorij.dart';
import '../features/about/o_aplikaciji_ekran.dart';
import '../features/analitika/analitika_ekran.dart';
import '../features/autentifikacija/prijava_ekran.dart';
import '../features/autentifikacija/registracija_ekran.dart';
import '../features/clanci/clanci_ekran.dart';
import '../features/dashboard/pocetna_ekran.dart';
import '../features/izvjestaj/izvjestaj_ekran.dart';
import '../features/kalendar/kalendar_ekran.dart';
import '../features/kalendar/kalendar_provider.dart';
import '../features/obavijesti/obavijesti_ekran.dart';
import '../features/pocetak/dobrodoslica_ekran.dart';
import '../features/pocetak/splash_ekran.dart';
import '../features/ovulacija/temperatura_ekran.dart';
import '../features/ovulacija/temperatura_provider.dart';
import '../features/pocetak/uvod_ekran.dart';
import '../features/podsjetnici/podsjetnici_ekran.dart';
import '../features/postavke/postavke_ekran.dart';
import '../features/postavke/postavke_teme_ekran.dart';
import '../features/profil/profil_ekran.dart';
import '../features/profil/profil_provider.dart';
import '../features/simptomi/historija_simptoma_ekran.dart';
import '../features/simptomi/historija_simptoma_provider.dart';
import '../features/simptomi/simptomi_ekran.dart';
import '../features/simptomi/simptomi_provider.dart';

/// Nazivi ruta i mapa ruta. Alma i Hana se dodaju ovdje.
class Rute {
  Rute._();

  static const splash = '/';
  static const dobrodoslica = '/dobrodoslica';
  static const uvod = '/uvod';
  static const prijava = '/prijava';
  static const registracija = '/registracija';
  static const pocetna = '/pocetna';
  static const postavkeTeme = '/postavke-teme';
  static const oAplikaciji = '/o-aplikaciji';
  static const kalendar = '/kalendar';
  static const profil = '/profil';
  static const postavke = '/postavke';
  static const obavijesti = '/obavijesti';
  static const podsjetnici = '/podsjetnici';
  static const analitika = '/analitika';
  static const simptomi = '/simptomi';
  static const historijaSimptoma = '/historija-simptoma';
  static const clanci = '/clanci';
  static const izvjestaj = '/izvjestaj';
  static const temperatura = '/temperatura';

  static final Map<String, WidgetBuilder> mapa = {
    splash: (_) => const SplashEkran(),
    dobrodoslica: (_) => const DobrodoslicaEkran(),
    uvod: (_) => const UvodEkran(),
    prijava: (_) => const PrijavaEkran(),
    registracija: (_) => const RegistracijaEkran(),
    pocetna: (_) => const PocetnaEkran(),
    postavkeTeme: (_) => const PostavkeTemeEkran(),
    oAplikaciji: (_) => const OAplikacijiEkran(),
    kalendar: (kontekst) {
      // Zadane vrijednosti dolaze iz profila, pa kalendar i dashboard
      // računaju s istom dužinom ciklusa.
      final profil = kontekst.read<ProfilProvider>();
      return ChangeNotifierProvider(
        create: (_) => KalendarProvider(
          CiklusRepozitorij(),
          zadanaDuzinaCiklusa: profil.duzinaCiklusa,
          zadanoTrajanjeMenstruacije: profil.trajanjeMenstruacije,
        )..ucitaj(),
        child: const KalendarEkran(),
      );
    },
    profil: (_) => const ProfilEkran(),
    postavke: (_) => const PostavkeEkran(),
    obavijesti: (_) => const ObavijestiEkran(),
    podsjetnici: (_) => const PodsjetniciEkran(),
    analitika: (_) => const AnalitikaEkran(),
    clanci: (_) => const ClanciEkran(),
    simptomi: (kontekst) {
      final datum = ModalRoute.of(kontekst)!.settings.arguments as DateTime;
      return ChangeNotifierProvider(
        create: (_) => SimptomiProvider(CiklusRepozitorij(), datum)..ucitaj(),
        child: const SimptomiEkran(),
      );
    },
    historijaSimptoma: (_) => ChangeNotifierProvider(
          create: (_) =>
              HistorijaSimptomaProvider(CiklusRepozitorij())..ucitaj(),
          child: const HistorijaSimptomaEkran(),
        ),
    temperatura: (kontekst) {
      final datum = ModalRoute.of(kontekst)!.settings.arguments as DateTime;
      return ChangeNotifierProvider(
        create: (_) => TemperaturaProvider(CiklusRepozitorij(), datum)..ucitaj(),
        child: const TemperaturaEkran(),
      );
    },
    izvjestaj: (_) => const IzvjestajEkran(),
  };
}