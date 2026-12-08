import 'package:flutter/material.dart';
import '../../core/widgets/luna_app_bar.dart';
import '../../core/widgets/luna_kartica.dart';
import '../../core/widgets/luna_mjesec.dart';
import '../../core/widgets/luna_pozadina.dart';

class OAplikacijiEkran extends StatelessWidget {
  const OAplikacijiEkran({super.key});

  static const _verzija = '1.0.0';
  static const _tim = ['Adna Sarvan', 'Alma Ibrahimagić', 'Hana Jašarević'];

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const LunaAppBar(naslov: 'O aplikaciji'),
      body: LunaPozadina(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SizedBox(height: 16),
            const Center(child: LunaMjesec(velicina: 100)),
            const SizedBox(height: 16),
            Center(
              child: Text('Luna', style: tema.textTheme.headlineMedium),
            ),
            Center(
              child: Text(
                'Verzija $_verzija',
                style: tema.textTheme.bodyMedium?.copyWith(
                  color: tema.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 24),
            LunaKartica(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('O Luni', style: tema.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(
                    'Luna ti pomaže da pratiš menstrualni ciklus, simptome i '
                    'raspoloženje, da procijeniš plodne dane i ovulaciju, te da '
                    'dobiješ podsjetnike, pregled statistike i izvještaj za ginekologa.',
                    style: tema.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            LunaKartica(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tim', style: tema.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  for (final ime in _tim)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text(ime, style: tema.textTheme.bodyMedium),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    'Razvoj mobilnih aplikacija, UNZE, PTF, 2026/2027',
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            LunaKartica(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, color: tema.colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Luna ne zamjenjuje savjet ljekara. Predviđanja menstruacije, '
                      'ovulacije i plodnih dana su samo procjene na osnovu tvojih '
                      'unosa i ne smiju se koristiti kao jedina metoda kontracepcije '
                      'ili dijagnostike. Za zdravstvene probleme obrati se ginekologu.',
                      style: tema.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}