import 'package:flutter/material.dart';
import 'core/rute.dart';
import 'core/theme/luna_tema.dart';

void main() {
  runApp(const LunaAplikacija());
}

class LunaAplikacija extends StatelessWidget {
  const LunaAplikacija({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Luna',
      debugShowCheckedModeBanner: false,
      theme: LunaTema.svijetla(),
      darkTheme: LunaTema.tamna(),
      initialRoute: Rute.splash,
      routes: Rute.mapa,
    );
  }
}