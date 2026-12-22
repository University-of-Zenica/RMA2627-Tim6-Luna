import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/widgets/luna_app_bar.dart';
import '../../core/widgets/luna_dugme.dart';
import '../../core/widgets/luna_kartica.dart';
import 'simptomi_provider.dart';

class SimptomiEkran extends StatefulWidget {
  const SimptomiEkran({super.key});

  @override
  State<SimptomiEkran> createState() => _SimptomiEkranState();
}

class _SimptomiEkranState extends State<SimptomiEkran> {
  final TextEditingController _biljeskaKontroler = TextEditingController();
  bool _biljeskaPopunjena = false;

  @override
  void dispose() {
    _biljeskaKontroler.dispose();
    super.dispose();
  }

  Future<void> _spremi(SimptomiProvider provider) async {
    await provider.spremi();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Unos je spremljen.')));
    Navigator.pop(context, true);
  }

  Widget _slider({
    required String naslov,
    required double vrijednost,
    required double max,
    required int podjela,
    required ValueChanged<double> naPromjeni,
    String jedinica = '',
  }) {
    final tekstTema = Theme.of(context).textTheme;
    final prikaz = vrijednost == vrijednost.roundToDouble()
        ? vrijednost.toInt().toString()
        : vrijednost.toStringAsFixed(1);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$naslov: $prikaz$jedinica', style: tekstTema.bodyMedium),
          Slider(
            value: vrijednost,
            min: 0,
            max: max,
            divisions: podjela,
            label: '$prikaz$jedinica',
            onChanged: naPromjeni,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SimptomiProvider>();
    final tekstTema = Theme.of(context).textTheme;
    final formatDatuma = DateFormat('d. MMMM yyyy', 'bs');

    // Tekst bilješke punimo jednom, kad se učita postojeći unos.
    if (!provider.ucitava && !_biljeskaPopunjena) {
      _biljeskaKontroler.text = provider.biljeska;
      _biljeskaPopunjena = true;
    }

    return Scaffold(
      appBar: const LunaAppBar(naslov: 'Unos simptoma'),
      body: provider.ucitava
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  formatDatuma.format(provider.datum),
                  style: tekstTema.titleLarge,
                ),
                if (provider.jeIzmjena)
                  Text('Uređuješ postojeći unos.', style: tekstTema.bodySmall),
                const SizedBox(height: 12),
                LunaKartica(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Kako se osjećaš', style: tekstTema.titleMedium),
                      const SizedBox(height: 8),
                      _slider(
                        naslov: 'Bol',
                        vrijednost: provider.bol,
                        max: 10,
                        podjela: 10,
                        naPromjeni: provider.postaviBol,
                      ),
                      _slider(
                        naslov: 'Grčevi',
                        vrijednost: provider.grcevi,
                        max: 10,
                        podjela: 10,
                        naPromjeni: provider.postaviGrceve,
                      ),
                      _slider(
                        naslov: 'PMS',
                        vrijednost: provider.pms,
                        max: 10,
                        podjela: 10,
                        naPromjeni: provider.postaviPms,
                      ),
                      _slider(
                        naslov: 'Energija',
                        vrijednost: provider.energija,
                        max: 10,
                        podjela: 10,
                        naPromjeni: provider.postaviEnergiju,
                      ),
                      _slider(
                        naslov: 'San',
                        vrijednost: provider.san,
                        max: 12,
                        podjela: 24,
                        jedinica: ' h',
                        naPromjeni: provider.postaviSan,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                LunaKartica(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Raspoloženje', style: tekstTema.titleMedium),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final r in SimptomiProvider.raspolozenja)
                            ChoiceChip(
                              label: Text(r),
                              selected: provider.raspolozenje == r,
                              onSelected: (_) => provider.postaviRaspolozenje(r),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                LunaKartica(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Bilješka', style: tekstTema.titleMedium),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _biljeskaKontroler,
                        maxLines: 4,
                        onChanged: provider.postaviBiljesku,
                        decoration: InputDecoration(
                          hintText: 'Npr. glavobolja, umor, žudnja za slatkim...',
                          filled: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                LunaDugme(
                  tekst: 'Spremi',
                  ikona: Icons.check,
                  ucitava: provider.sprema,
                  onPressed: () => _spremi(provider),
                ),
              ],
            ),
    );
  }
}