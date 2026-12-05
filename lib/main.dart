import 'package:flutter/material.dart';
import 'core/theme/luna_tema.dart';
import 'core/widgets/luna_app_bar.dart';
import 'core/widgets/luna_dugme.dart';
import 'core/widgets/luna_input_polje.dart';
import 'core/widgets/luna_kartica.dart';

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
      home: const _PrikazDizajna(),
    );
  }
}

class _PrikazDizajna extends StatelessWidget {
  const _PrikazDizajna();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const LunaAppBar(naslov: 'Luna'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const LunaKartica(child: Text('Primjer kartice')),
          const SizedBox(height: 16),
          const LunaInputPolje(labela: 'Email', ikona: Icons.email_outlined),
          const SizedBox(height: 16),
          LunaDugme(tekst: 'Nastavi', onPressed: () {}),
          const SizedBox(height: 12),
          LunaDugme(tekst: 'Odustani', ispunjeno: false, onPressed: () {}),
        ],
      ),
    );
  }
}