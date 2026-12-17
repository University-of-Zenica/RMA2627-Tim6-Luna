import 'package:flutter/material.dart';
import '../features/about/o_aplikaciji_ekran.dart';
import '../features/autentifikacija/prijava_ekran.dart';
import '../features/autentifikacija/registracija_ekran.dart';
import '../features/dashboard/pocetna_ekran.dart';
import '../features/pocetak/dobrodoslica_ekran.dart';
import '../features/pocetak/splash_ekran.dart';
import '../features/pocetak/uvod_ekran.dart';
import '../features/postavke/postavke_teme_ekran.dart';
import '../features/profil/profil_ekran.dart';
import 'widgets/luna_app_bar.dart';
import '../features/postavke/postavke_ekran.dart';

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
  static const profil = '/profil';
  static const postavke = '/postavke';

  static final Map<String, WidgetBuilder> mapa = {
    splash: (_) => const SplashEkran(),
    dobrodoslica: (_) => const DobrodoslicaEkran(),
    uvod: (_) => const UvodEkran(),
    prijava: (_) => const PrijavaEkran(),
    registracija: (_) => const RegistracijaEkran(),
    pocetna: (_) => const PocetnaEkran(),
    postavkeTeme: (_) => const PostavkeTemeEkran(),
    oAplikaciji: (_) => const OAplikacijiEkran(),
    profil: (_) => const ProfilEkran(),
    postavke: (_) => const PostavkeEkran(),
  };
}