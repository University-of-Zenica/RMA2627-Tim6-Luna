import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/utils/datum_pomocnik.dart';
import '../../core/widgets/luna_app_bar.dart';
import '../../core/widgets/luna_dugme.dart';
import '../../core/widgets/luna_kartica.dart';
import '../../data/modeli/ovulacijski_test.dart';
import '../../data/modeli/temperatura.dart';
import 'temperatura_provider.dart';

class TemperaturaEkran extends StatefulWidget {
  const TemperaturaEkran({super.key});

  @override
  State<TemperaturaEkran> createState() => _TemperaturaEkranState();
}

class _TemperaturaEkranState extends State<TemperaturaEkran> {
  final TextEditingController _kontroler = TextEditingController();
  bool _popunjeno = false;
  String? _greska;

  final DateFormat _formatDatuma = DateFormat('d. MMM yyyy', 'bs');

  @override
  void dispose() {
    _kontroler.dispose();
    super.dispose();
  }

  String _prikaz(double v) => v.toStringAsFixed(2).replaceAll('.', ',');

  void _poruka(String tekst) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tekst)));
  }

  Future<void> _spremiTemperaturu(TemperaturaProvider provider) async {
    final greska = await provider.spremiTemperaturu(_kontroler.text);
    if (!mounted) return;
    setState(() => _greska = greska);
    if (greska == null) _poruka('Temperatura je spremljena.');
  }

  Future<void> _dodajTest(TemperaturaProvider provider, String rezultat) async {
    final greska = await provider.dodajTest(rezultat);
    if (!mounted) return;
    _poruka(greska ?? 'Test je spremljen.');
  }

  Future<bool> _potvrdi(String naslov) async {
    final potvrda = await showDialog<bool>(
      context: context,
      builder: (kontekst) => AlertDialog(
        title: Text(naslov),
        content: const Text('Da li sigurno želiš obrisati ovaj unos?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(kontekst, false),
            child: const Text('Odustani'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(kontekst, true),
            child: const Text('Obriši'),
          ),
        ],
      ),
    );
    return potvrda == true;
  }

  Future<void> _obrisiTemperaturu(
      TemperaturaProvider provider, Temperatura t) async {
    if (await _potvrdi('Brisanje temperature') && mounted) {
      await provider.obrisiTemperaturu(t);
    }
  }

  Future<void> _obrisiTest(
      TemperaturaProvider provider, OvulacijskiTest test) async {
    if (await _potvrdi('Brisanje testa') && mounted) {
      await provider.obrisiTest(test);
    }
  }

  Widget _graf(TemperaturaProvider provider) {
    final tekstTema = Theme.of(context).textTheme;
    final boja = Theme.of(context).colorScheme.primary;
    final tacke = provider.temperatureZaGraf;

    if (tacke.isEmpty) {
      return Text(
        'Još nema unesenih temperatura u posljednjih 30 dana.',
        style: tekstTema.bodyMedium,
      );
    }

    final pocetak = provider.pocetakProzora;
    final spots = [
      for (final t in tacke)
        FlSpot(
          DatumPomocnik.razlikaUDanima(pocetak, t.datum).toDouble(),
          t.vrijednost,
        ),
    ];

    var najmanja = tacke.first.vrijednost;
    var najveca = tacke.first.vrijednost;
    for (final t in tacke) {
      if (t.vrijednost < najmanja) najmanja = t.vrijednost;
      if (t.vrijednost > najveca) najveca = t.vrijednost;
    }
    // Granice zaokružene na 0,5, da oznake na osi budu čitljive.
    final minY = ((najmanja - 0.1) * 2).floorToDouble() / 2;
    var maxY = ((najveca + 0.1) * 2).ceilToDouble() / 2;
    if (maxY - minY < 1) maxY = minY + 1;

    return SizedBox(
      height: 220,
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: (TemperaturaProvider.danaNaGrafu - 1).toDouble(),
          minY: minY,
          maxY: maxY,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 0.5,
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                interval: 0.5,
                getTitlesWidget: (vrijednost, meta) => Text(
                  vrijednost.toStringAsFixed(1),
                  style: tekstTema.bodySmall,
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                interval: 7,
                getTitlesWidget: (vrijednost, meta) {
                  final dan = DatumPomocnik.dodajDane(
                    pocetak,
                    vrijednost.toInt(),
                  );
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      DateFormat('d.M.').format(dan),
                      style: tekstTema.bodySmall,
                    ),
                  );
                },
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: false,
              color: boja,
              barWidth: 3,
              dotData: FlDotData(show: true),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TemperaturaProvider>();
    final tekstTema = Theme.of(context).textTheme;

    // Polje punimo jednom, kad se učita postojeće mjerenje za taj dan.
    if (!provider.ucitava && !_popunjeno) {
      final postojeca = provider.temperaturaZaDatum;
      if (postojeca != null) _kontroler.text = _prikaz(postojeca.vrijednost);
      _popunjeno = true;
    }

    return Scaffold(
      appBar: const LunaAppBar(naslov: 'Temperatura i testovi'),
      body: provider.ucitava
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  _formatDatuma.format(provider.datum),
                  style: tekstTema.titleLarge,
                ),
                const SizedBox(height: 12),
                LunaKartica(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Bazalna temperatura',
                          style: tekstTema.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        'Mjeri se ujutro, odmah nakon buđenja, prije ustajanja.',
                        style: tekstTema.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _kontroler,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Temperatura',
                          suffixText: '°C',
                          errorText: _greska,
                          filled: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      LunaDugme(
                        tekst: 'Spremi temperaturu',
                        ikona: Icons.check,
                        onPressed: () => _spremiTemperaturu(provider),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                LunaKartica(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Temperatura u posljednjih 30 dana',
                          style: tekstTema.titleMedium),
                      const SizedBox(height: 12),
                      _graf(provider),
                      const SizedBox(height: 8),
                      Text(
                        'Nakon ovulacije temperatura obično poraste za '
                        'oko 0,2 do 0,5 °C. To je samo pokazatelj, a ne '
                        'dokaz ovulacije.',
                        style: tekstTema.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                LunaKartica(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Ovulacijski (LH) test',
                          style: tekstTema.titleMedium),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: LunaDugme(
                              tekst: 'Pozitivan',
                              ikona: Icons.add_circle_outline,
                              onPressed: () => _dodajTest(
                                  provider, OvulacijskiTest.pozitivan),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: LunaDugme(
                              tekst: 'Negativan',
                              ikona: Icons.remove_circle_outline,
                              ispunjeno: false,
                              onPressed: () => _dodajTest(
                                  provider, OvulacijskiTest.negativan),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text('Zadnja mjerenja', style: tekstTema.titleMedium),
                const SizedBox(height: 8),
                if (provider.zadnjeTemperature.isEmpty)
                  Text('Još nema mjerenja.', style: tekstTema.bodyMedium)
                else
                  for (final t in provider.zadnjeTemperature)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: LunaKartica(
                        padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${_formatDatuma.format(t.datum)}: '
                                '${_prikaz(t.vrijednost)} °C',
                                style: tekstTema.bodyMedium,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              tooltip: 'Obriši',
                              onPressed: () => _obrisiTemperaturu(provider, t),
                            ),
                          ],
                        ),
                      ),
                    ),
                const SizedBox(height: 16),
                Text('Zadnji testovi', style: tekstTema.titleMedium),
                const SizedBox(height: 8),
                if (provider.testovi.isEmpty)
                  Text('Još nema testova.', style: tekstTema.bodyMedium)
                else
                  for (final test in provider.testovi.take(10))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: LunaKartica(
                        padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${_formatDatuma.format(test.datum)}: '
                                '${test.jePozitivan ? 'pozitivan' : 'negativan'}',
                                style: tekstTema.bodyMedium,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              tooltip: 'Obriši',
                              onPressed: () => _obrisiTest(provider, test),
                            ),
                          ],
                        ),
                      ),
                    ),
              ],
            ),
    );
  }
}