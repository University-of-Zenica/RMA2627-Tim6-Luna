import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/postavke_provider.dart';
import 'core/rute.dart';
import 'core/theme/pristupacnost.dart';
import 'core/theme/theme_provider.dart';
import 'data/baza/baza_podataka.dart';
import 'features/autentifikacija/auth_provider.dart';
import 'features/obavijesti/obavijesti_provider.dart';
import 'features/podsjetnici/podsjetnici_provider.dart';
import 'features/profil/profil_provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'features/clanci/clanci_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await BazaPodataka.instanca.baza; // otvara bazu i kreira tabele
  await initializeDateFormatting('bs'); // nazivi mjeseci i dana na bosanskom

  final themeProvider = ThemeProvider();
  await themeProvider.ucitajPostavke();

  final postavkeProvider = PostavkeProvider();
  await postavkeProvider.ucitajPostavke();

  final authProvider = AuthProvider();
  await authProvider.ucitajSesiju();

  final profilProvider = ProfilProvider(dohvatiToken: () => authProvider.token);
  await profilProvider.ucitajProfil();

  final obavijestiProvider = ObavijestiProvider();
  await obavijestiProvider.ucitajPostavke();

  final podsjetniciProvider = PodsjetniciProvider();
  await podsjetniciProvider.ucitaj();

  final clanciProvider = ClanciProvider();
  clanciProvider.ucitaj(); // bez await, da pokretanje ne čeka server

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider.value(value: postavkeProvider),
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider.value(value: profilProvider),
        ChangeNotifierProvider.value(value: obavijestiProvider),
        ChangeNotifierProvider.value(value: podsjetniciProvider),
        ChangeNotifierProvider.value(value: clanciProvider),
      ],
      child: const LunaAplikacija(),
    ),
  );
}

class LunaAplikacija extends StatelessWidget {
  const LunaAplikacija({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final postavke = context.watch<PostavkeProvider>();

    return MaterialApp(
      title: 'Luna',
      debugShowCheckedModeBanner: false,
      theme: Pristupacnost.primijeni(
        themeProvider.svijetlaTema,
        postavke.visokiKontrast,
      ),
      darkTheme: Pristupacnost.primijeni(
        themeProvider.tamnaTema,
        postavke.visokiKontrast,
      ),
      themeMode: themeProvider.rezimTeme,
      builder: (context, child) {
        // Veličina teksta iz postavki množi se sa sistemskom veličinom telefona.
        final sistemska = MediaQuery.textScalerOf(context).scale(1.0);
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(sistemska * postavke.velicinaFonta),
          ),
          child: child!,
        );
      },
      initialRoute: Rute.splash,
      routes: Rute.mapa,
    );
  }
}