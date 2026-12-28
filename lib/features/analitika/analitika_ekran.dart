import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../core/prevodi.dart';
import '../../core/theme/luna_boje.dart';
import '../../core/widgets/luna_app_bar.dart';
import '../../core/widgets/luna_kartica.dart';
import '../../core/widgets/luna_pozadina.dart';
import '../../data/repozitoriji/ciklus_repozitorij.dart';
import 'analitika_podaci.dart';
import '../../core/rute.dart';
import '../../core/widgets/luna_dugme.dart';

class AnalitikaEkran extends StatefulWidget {
  const AnalitikaEkran({super.key});

  @override
  State<AnalitikaEkran> createState() => _AnalitikaEkranState();
}

class _AnalitikaEkranState extends State<AnalitikaEkran> {
  AnalitikaPodaci? _podaci;

  @override
  void initState() {
    super.initState();
    _ucitaj();
  }

  Future<void> _ucitaj() async {
    final ciklusi = await CiklusRepozitorij().dohvatiCikluse();
    if (!mounted) return;
    setState(() => _podaci = AnalitikaPodaci.izracunaj(ciklusi));
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final podaci = _podaci;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: LunaAppBar(naslov: context.t('an_naslov')),
      body: LunaPozadina(
        child: podaci == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(
                  20,
                  kToolbarHeight + 8,
                  20,
                  24,
                ),
                children: [
                  if (!podaci.imaPodataka)
                    LunaKartica(
                      child: Text(
                        context.t('an_prazno'),
                        style: tema.textTheme.bodyMedium,
                      ),
                    )
                  else ...[
                    _StatistikaRed(podaci: podaci),
                    const SizedBox(height: 12),
                    _PravilnostKartica(podaci: podaci),
                    const SizedBox(height: 12),
                    _GrafKartica(podaci: podaci),
                  ],
                  const SizedBox(height: 12),
                                    const SizedBox(height: 12),
                  LunaDugme(
                    tekst: context.t('iz_naslov'),
                    ikona: Icons.picture_as_pdf_rounded,
                    onPressed: () => Navigator.pushNamed(context, Rute.izvjestaj),
                  ),
                  Text(
                    context.t('an_procjena'),
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _StatistikaRed extends StatelessWidget {
  final AnalitikaPodaci podaci;

  const _StatistikaRed({required this.podaci});

  @override
  Widget build(BuildContext context) {
    final dana = context.t('an_dana');
    final trajanje = podaci.prosjecnoTrajanje;

    return Column(
      children: [
        _StatistikaKartica(
          naslov: context.t('an_prosjek'),
          vrijednost: '${podaci.prosjecnaDuzina!.toStringAsFixed(1)} $dana',
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatistikaKartica(
                naslov: context.t('an_najkraci'),
                vrijednost: '${podaci.najkraci} $dana',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatistikaKartica(
                naslov: context.t('an_najduzi'),
                vrijednost: '${podaci.najduzi} $dana',
              ),
            ),
          ],
        ),
        if (trajanje != null) ...[
          const SizedBox(height: 12),
          _StatistikaKartica(
            naslov: context.t('an_trajanje'),
            vrijednost: '${trajanje.toStringAsFixed(1)} $dana',
          ),
        ],
      ],
    );
  }
}

class _StatistikaKartica extends StatelessWidget {
  final String naslov;
  final String vrijednost;

  const _StatistikaKartica({required this.naslov, required this.vrijednost});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return SizedBox(
      width: double.infinity,
      child: LunaKartica(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              naslov,
              style: tema.textTheme.bodySmall?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              vrijednost,
              style: tema.textTheme.titleLarge?.copyWith(
                color: tema.colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PravilnostKartica extends StatelessWidget {
  final AnalitikaPodaci podaci;

  const _PravilnostKartica({required this.podaci});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final odstupanja = podaci.imaOdstupanja;

    return LunaKartica(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            odstupanja
                ? Icons.warning_amber_rounded
                : Icons.check_circle_outline_rounded,
            color: odstupanja ? LunaBoje.ovulacija : LunaBoje.plodniDani,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.t('an_regularnost'),
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  context.t(odstupanja ? 'an_nepravilan' : 'an_regularan'),
                  style: tema.textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  context.t(
                    odstupanja ? 'an_nepravilan_opis' : 'an_regularan_opis',
                  ),
                  style: tema.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GrafKartica extends StatelessWidget {
  final AnalitikaPodaci podaci;

  const _GrafKartica({required this.podaci});

  static const int _maxStubica = 12;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final sema = tema.colorScheme;

    // Prikazujemo samo posljednjih nekoliko ciklusa.
    final duzine = podaci.duzine.length > _maxStubica
        ? podaci.duzine.sublist(podaci.duzine.length - _maxStubica)
        : podaci.duzine;

    final grupe = <BarChartGroupData>[
      for (var i = 0; i < duzine.length; i++)
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: duzine[i].toDouble(),
              width: 16,
              borderRadius: BorderRadius.circular(4),
              // Ciklusi izvan 21-35 dana su drugačije obojeni.
              color: (duzine[i] < AnalitikaPodaci.kratakCiklus ||
                      duzine[i] > AnalitikaPodaci.dugCiklus)
                  ? LunaBoje.ovulacija
                  : sema.primary,
            ),
          ],
        ),
    ];

    return LunaKartica(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.t('an_graf'), style: tema.textTheme.titleMedium),
          const SizedBox(height: 16),
          SizedBox(
            height: 220,
            child: BarChart(
              BarChartData(
                minY: 0,
                gridData: const FlGridData(show: true, drawVerticalLine: false),
                borderData: FlBorderData(show: false),
                barGroups: grupe,
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: true, reservedSize: 32),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (vrijednost, meta) => Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '${vrijednost.toInt() + 1}',
                          style: tema.textTheme.bodySmall,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}