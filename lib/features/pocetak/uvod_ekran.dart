import 'package:flutter/material.dart';
import '../../core/rute.dart';
import '../../core/theme/luna_boje.dart';
import '../../core/widgets/luna_dugme.dart';
import '../../core/widgets/luna_pozadina.dart';
import '../../core/prevodi.dart';

class _Slajd {
  final IconData ikona;
  final String naslov;
  final String opis;

  const _Slajd(this.ikona, this.naslov, this.opis);
}

const _slajdovi = [
  _Slajd(Icons.calendar_month_rounded, 'slajd1_naslov', 'slajd1_opis'),
  _Slajd(Icons.mood_rounded, 'slajd2_naslov', 'slajd2_opis'),
  _Slajd(Icons.local_florist_rounded, 'slajd3_naslov', 'slajd3_opis'),
  _Slajd(Icons.notifications_active_rounded, 'slajd4_naslov', 'slajd4_opis'),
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
                child: Text(context.t('preskoci')),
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
                tekst: context.t(_zadnji ? 'pocni' : 'dalje'),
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
            context.t(slajd.naslov),
            textAlign: TextAlign.center,
            style: tema.textTheme.headlineMedium,
          ),
          const SizedBox(height: 12),
          Text(
            context.t(slajd.opis),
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