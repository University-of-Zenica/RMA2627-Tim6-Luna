import 'package:flutter/material.dart';
import '../features/about/o_aplikaciji_ekran.dart';
import '../features/pocetak/dobrodoslica_ekran.dart';
import '../features/pocetak/splash_ekran.dart';
import '../features/pocetak/uvod_ekran.dart';
import '../features/postavke/postavke_teme_ekran.dart';
import '../features/profil/profil_ekran.dart';
import 'widgets/luna_app_bar.dart';

/// Nazivi ruta i mapa ruta. Alma i Hana se dodaju ovdje.
class Rute {
  Rute._();

  static const splash = '/';
  static const dobrodoslica = '/dobrodoslica';
  static const uvod = '/uvod';
  static const prijava = '/prijava';
  static const postavkeTeme = '/postavke-teme';
  static const oAplikaciji = '/o-aplikaciji';
  static const profil = '/profil';

  static final Map<String, WidgetBuilder> mapa = {
    splash: (_) => const SplashEkran(),
    dobrodoslica: (_) => const DobrodoslicaEkran(),
    uvod: (_) => const UvodEkran(),
    prijava: (_) => const _PrivremenaPrijava(),
    postavkeTeme: (_) => const PostavkeTemeEkran(),
    oAplikaciji: (_) => const OAplikacijiEkran(),
    profil: (_) => const ProfilEkran(),
  };
}

/// Privremeni ekran, zamjenjuje se pravim u commitu 6.
class _PrivremenaPrijava extends StatelessWidget {
  const _PrivremenaPrijava();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: LunaAppBar(naslov: 'Prijava'),
      body: Center(child: Text('Prijava (uskoro)')),
    );
  }
}