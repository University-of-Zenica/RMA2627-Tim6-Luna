import 'package:flutter/material.dart';
import '../../core/rute.dart';
import '../../core/theme/luna_boje.dart';
import '../../core/widgets/luna_dugme.dart';
import '../../core/widgets/luna_pozadina.dart';

class _Slajd {
  final IconData ikona;
  final String naslov;
  final String opis;

  const _Slajd(this.ikona, this.naslov, this.opis);
}

const _slajdovi = [
  _Slajd(
    Icons.calendar_month_rounded,
    'Prati svoj ciklus',
    'Bilježi početak i kraj menstruacije i saznaj kada možeš očekivati sljedeću.',
  ),
  _Slajd(
    Icons.mood_rounded,
    'Razumij svoje tijelo',
    'Svakodnevno unosi simptome, raspoloženje, energiju i san.',
  ),
  _Slajd(
    Icons.local_florist_rounded,
    'Plodni dani i ovulacija',
    'Procjena plodnog perioda na osnovu historije tvojih ciklusa.',
  ),
  _Slajd(
    Icons.notifications_active_rounded,
    'Podsjetnici i izvještaji',
    'Obavijesti koje ne zaboravljaju i PDF izvještaj za ginekologa.',
  ),
];

class UvodEkran extends StatefulWidget {
  const UvodEkran({super.key});

  @override
  State<UvodEkran> createState() => _UvodEkranState();
}

class _UvodEkranState extends State<UvodEkran> {
  final _kontroler = PageController();
  int _trenutni = 0;

  bool get _zadnji => _trenutni == _slajdovi.length - 1;

  @override
  void dispose() {
    _kontroler.dispose();
    super.dispose();
  }

  void _naPrijavu() {
    Navigator.pushReplacementNamed(context, Rute.prijava);
  }

  void _dalje() {
    if (_zadnji) {
      _naPrijavu();
    } else {
      _kontroler.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final sema = Theme.of(context).colorScheme;

    return Scaffold(
      body: LunaPozadina(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _naPrijavu,
                child: const Text('Preskoči'),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _kontroler,
                itemCount: _slajdovi.length,
                onPageChanged: (i) => setState(() => _trenutni = i),
                itemBuilder: (context, i) => _SlajdSadrzaj(slajd: _slajdovi[i]),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_slajdovi.length, (i) {
                final aktivan = i == _trenutni;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: aktivan ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: aktivan ? sema.primary : sema.primary.withAlpha(80),
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: LunaDugme(
                tekst: _zadnji ? 'Počni' : 'Dalje',
                onPressed: _dalje,
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _SlajdSadrzaj extends StatelessWidget {
  final _Slajd slajd;

  const _SlajdSadrzaj({required this.slajd});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [LunaBoje.breskvaSvijetla, LunaBoje.breskva],
              ),
              boxShadow: [
                BoxShadow(
                  color: LunaBoje.ruza.withAlpha(60),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Icon(slajd.ikona, size: 80, color: LunaBoje.ruzaTamna),
          ),
          const SizedBox(height: 40),
          Text(
            slajd.naslov,
            textAlign: TextAlign.center,
            style: tema.textTheme.headlineMedium,
          ),
          const SizedBox(height: 12),
          Text(
            slajd.opis,
            textAlign: TextAlign.center,
            style: tema.textTheme.bodyLarge?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}