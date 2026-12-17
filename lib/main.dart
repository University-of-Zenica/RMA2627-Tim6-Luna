import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/rute.dart';
import 'core/theme/theme_provider.dart';
import 'data/baza/baza_podataka.dart';
import 'features/autentifikacija/auth_provider.dart';
import 'features/obavijesti/obavijesti_provider.dart';
import 'features/profil/profil_provider.dart';
import 'package:intl/date_symbol_data_local.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await BazaPodataka.instanca.baza; // otvara bazu i kreira tabele
  await initializeDateFormatting('bs'); // nazivi mjeseci i dana na bosanskom

  final themeProvider = ThemeProvider();
  await themeProvider.ucitajPostavke();

  final authProvider = AuthProvider();
  await authProvider.ucitajSesiju();

  final profilProvider = ProfilProvider();
  await profilProvider.ucitajProfil();

  final obavijestiProvider = ObavijestiProvider();
  await obavijestiProvider.ucitajPostavke();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider.value(value: profilProvider),
        ChangeNotifierProvider.value(value: obavijestiProvider),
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

    return MaterialApp(
      title: 'Luna',
      debugShowCheckedModeBanner: false,
      theme: themeProvider.svijetlaTema,
      darkTheme: themeProvider.tamnaTema,
      themeMode: themeProvider.rezimTeme,
      initialRoute: Rute.splash,
      routes: Rute.mapa,
    );
  }
}