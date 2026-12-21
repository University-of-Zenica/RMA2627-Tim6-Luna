import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/prevodi.dart';
import '../../core/theme/luna_boje.dart';
import '../../core/widgets/luna_dugme.dart';
import '../../core/widgets/luna_kartica.dart';
import '../../data/modeli/faza_ciklusa.dart';
import 'dashboard_podaci.dart';

/// Prikazuje se dok korisnica još nema nijedan unesen ciklus.
class PraznoStanjeKartica extends StatelessWidget {
  final VoidCallback naUnos;

  const PraznoStanjeKartica({super.key, required this.naUnos});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return LunaKartica(
      child: Column(
        children: [
          Icon(
            Icons.calendar_month_rounded,
            size: 48,
            color: tema.colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(
            context.t('dash_prazno_naslov'),
            textAlign: TextAlign.center,
            style: tema.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            context.t('dash_prazno_opis'),
            textAlign: TextAlign.center,
            style: tema.textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          LunaDugme(tekst: context.t('dash_unesi'), onPressed: naUnos),
        ],
      ),
    );
  }
}

/// Trenutna faza, dani do menstruacije i dan ciklusa.
class FazaKartica extends StatelessWidget {
  final DashboardPodaci podaci;

  const FazaKartica({super.key, required this.podaci});

  Color _bojaFaze(FazaCiklusa? faza) => switch (faza) {
        FazaCiklusa.menstrualna => LunaBoje.menstruacija,
        FazaCiklusa.folikularna => LunaBoje.plodniDani,
        FazaCiklusa.ovulacija => LunaBoje.ovulacija,
        FazaCiklusa.lutealna => LunaBoje.ruza,
        null => LunaBoje.tekstSlab,
      };

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final slab = tema.colorScheme.onSurfaceVariant;
    final dana = podaci.danaDoMenstruacije;
    final faza = podaci.faza;

    return LunaKartica(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.circle, size: 14, color: _bojaFaze(faza)),
              const SizedBox(width: 8),
              Text(
                context.t('dash_faza'),
                style: tema.textTheme.bodySmall?.copyWith(color: slab),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            faza == null ? '-' : context.t('faza_${faza.name}'),
            style: tema.textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),
          if (dana == 0)
            Text(context.t('dash_danas'), style: tema.textTheme.titleMedium)
          else ...[
            Text(
              context.t(dana > 0 ? 'dash_dana_do' : 'dash_kasni'),
              style: tema.textTheme.bodyMedium?.copyWith(color: slab),
            ),
            Text(
              '${dana.abs()}',
              style: tema.textTheme.headlineMedium?.copyWith(
                fontSize: 56,
                color: tema.colorScheme.primary,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            '${context.t('dash_dan_ciklusa')}: ${podaci.danCiklusa}',
            style: tema.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

/// Plodni prozor i procijenjena ovulacija.
class PlodniProzorKartica extends StatelessWidget {
  final DashboardPodaci podaci;
  final DateFormat format;

  const PlodniProzorKartica({
    super.key,
    required this.podaci,
    required this.format,
  });

  String _status(BuildContext context) => switch (podaci.plodniStatus) {
        PlodniStatus.utoku => context.t('dash_plodni_sada'),
        PlodniStatus.uskoro => context.t('dash_plodni_uskoro'),
        PlodniStatus.proslo => context.t('dash_plodni_proslo'),
      };

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return LunaKartica(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.local_florist_rounded, color: LunaBoje.plodniDani),
              const SizedBox(width: 8),
              Text(
                context.t('dash_plodni_prozor'),
                style: tema.textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${format.format(podaci.plodniPocetak)} – ${format.format(podaci.plodniKraj)}',
            style: tema.textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(_status(context), style: tema.textTheme.bodyMedium),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.egg_alt_outlined, size: 18, color: LunaBoje.ovulacija),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${context.t('dash_ovulacija')}: ${format.format(podaci.ovulacija)}',
                  style: tema.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Mala kartica-prečica (kalendar, obavijesti).
class PrecacaKartica extends StatelessWidget {
  final IconData ikona;
  final String naslov;
  final VoidCallback naTap;

  const PrecacaKartica({
    super.key,
    required this.ikona,
    required this.naslov,
    required this.naTap,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return LunaKartica(
      onTap: naTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikona, size: 28, color: tema.colorScheme.primary),
          const SizedBox(height: 8),
          Text(
            naslov,
            textAlign: TextAlign.center,
            style: tema.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}