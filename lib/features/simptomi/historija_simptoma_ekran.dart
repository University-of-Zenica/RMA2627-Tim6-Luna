import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/rute.dart';
import '../../core/widgets/luna_app_bar.dart';
import '../../core/widgets/luna_kartica.dart';
import '../../data/modeli/dnevni_unos.dart';
import 'historija_simptoma_provider.dart';

class HistorijaSimptomaEkran extends StatelessWidget {
  const HistorijaSimptomaEkran({super.key});

  String _sazetak(DnevniUnos unos) {
    final dijelovi = <String>[
      if (unos.bol != null) 'Bol ${unos.bol}',
      if (unos.grcevi != null) 'Grčevi ${unos.grcevi}',
      if (unos.pms != null) 'PMS ${unos.pms}',
      if (unos.energija != null) 'Energija ${unos.energija}',
      if (unos.san != null) 'San ${unos.san} h',
    ];
    return dijelovi.join(' · ');
  }

  Future<void> _uredi(BuildContext context, DnevniUnos unos) async {
    final provider = context.read<HistorijaSimptomaProvider>();
    await Navigator.pushNamed(context, Rute.simptomi, arguments: unos.datum);
    await provider.ucitaj(); // osvježi listu po povratku
  }

  Future<void> _potvrdiBrisanje(BuildContext context, DnevniUnos unos) async {
    final provider = context.read<HistorijaSimptomaProvider>();
    final potvrda = await showDialog<bool>(
      context: context,
      builder: (kontekst) => AlertDialog(
        title: const Text('Brisanje unosa'),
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
    if (potvrda == true) await provider.obrisi(unos);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HistorijaSimptomaProvider>();
    final tekstTema = Theme.of(context).textTheme;
    final formatMjeseca = DateFormat('MMMM yyyy', 'bs');
    final formatDana = DateFormat('EEEE, d. MMM', 'bs');

    return Scaffold(
      appBar: const LunaAppBar(naslov: 'Historija simptoma'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  tooltip: 'Prethodni mjesec',
                  onPressed: provider.prethodniMjesec,
                ),
                Expanded(
                  child: Text(
                    formatMjeseca.format(provider.mjesec),
                    textAlign: TextAlign.center,
                    style: tekstTema.titleMedium,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  tooltip: 'Sljedeći mjesec',
                  onPressed:
                      provider.jeTekuciMjesec ? null : provider.sljedeciMjesec,
                ),
              ],
            ),
          ),
          Expanded(
            child: provider.ucitava
                ? const Center(child: CircularProgressIndicator())
                : provider.unosi.isEmpty
                    ? Center(
                        child: Text(
                          'Nema unosa za ovaj mjesec.',
                          style: tekstTema.bodyMedium,
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: provider.unosi.length,
                        itemBuilder: (kontekst, i) {
                          final unos = provider.unosi[i];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: LunaKartica(
                              padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
                              onTap: () => _uredi(context, unos),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          formatDana.format(unos.datum),
                                          style: tekstTema.titleMedium,
                                        ),
                                        if (unos.raspolozenje != null)
                                          Text(
                                            'Raspoloženje: ${unos.raspolozenje}',
                                            style: tekstTema.bodyMedium,
                                          ),
                                        Text(
                                          _sazetak(unos),
                                          style: tekstTema.bodySmall,
                                        ),
                                        if (unos.biljeska != null)
                                          Text(
                                            unos.biljeska!,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: tekstTema.bodySmall,
                                          ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline),
                                    tooltip: 'Obriši',
                                    onPressed: () =>
                                        _potvrdiBrisanje(context, unos),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}