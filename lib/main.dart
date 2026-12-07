import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/rute.dart';
import 'core/theme/theme_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final themeProvider = ThemeProvider();
  await themeProvider.ucitajPostavke();

  runApp(
    ChangeNotifierProvider.value(
      value: themeProvider,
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