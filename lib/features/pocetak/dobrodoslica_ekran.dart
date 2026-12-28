import 'package:flutter/material.dart';
import '../../core/prevodi.dart';
import '../../core/rute.dart';
import '../../core/widgets/luna_dugme.dart';
import '../../core/widgets/luna_mjesec.dart';
import '../../core/widgets/luna_pozadina.dart';

class DobrodoslicaEkran extends StatelessWidget {
  const DobrodoslicaEkran({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Scaffold(
      body: LunaPozadina(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  icon: const Icon(Icons.settings_rounded),
                  onPressed: () => Navigator.pushNamed(context, Rute.postavke),
                ),
              ),
              const Spacer(flex: 2),
              const LunaMjesec(velicina: 150),
              const SizedBox(height: 32),
              Text(
                'Luna',
                style: tema.textTheme.headlineMedium?.copyWith(fontSize: 40),
              ),
              const SizedBox(height: 8),
              Text(
                context.t('dobrodoslica_podnaslov'),
                style: tema.textTheme.bodyLarge?.copyWith(
                  color: tema.colorScheme.onSurfaceVariant,
                ),
              ),
              const Spacer(flex: 3),
              LunaDugme(
                tekst: context.t('zapocni'),
                onPressed: () => Navigator.pushNamed(context, Rute.uvod),
              ),
              const SizedBox(height: 12),
              LunaDugme(
                tekst: context.t('vec_imam_racun'),
                ispunjeno: false,
                onPressed: () => Navigator.pushNamed(context, Rute.prijava),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.pushNamed(context, Rute.oAplikaciji),
                child: Text(context.t('o_aplikaciji')),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}