import 'package:flutter/material.dart';
import '../../core/prevodi.dart';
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
      appBar: LunaAppBar(naslov: context.t('o_aplikaciji')),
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
                '${context.t('ab_verzija')} $_verzija',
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
                  Text(
                    context.t('ab_o_luni'),
                    style: tema.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.t('ab_opis'),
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
                  Text(context.t('ab_tim'), style: tema.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  for (final ime in _tim)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text(ime, style: tema.textTheme.bodyMedium),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    context.t('ab_predmet'),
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
                  Icon(
                    Icons.info_outline_rounded,
                    color: tema.colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      context.t('ab_napomena'),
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