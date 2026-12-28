import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/postavke_provider.dart';
import '../../core/prevodi.dart';
import '../../core/rute.dart';
import '../../core/widgets/luna_app_bar.dart';
import '../../core/widgets/luna_kartica.dart';
import '../../data/modeli/dnevni_unos.dart';
import 'historija_simptoma_provider.dart';

class HistorijaSimptomaEkran extends StatelessWidget {
  const HistorijaSimptomaEkran({super.key});

  String _sazetak(BuildContext context, DnevniUnos unos) {
    final dijelovi = <String>[
      if (unos.bol != null) '${context.t('simp_bol')} ${unos.bol}',
      if (unos.grcevi != null) '${context.t('simp_grcevi')} ${unos.grcevi}',
      if (unos.pms != null) '${context.t('simp_pms')} ${unos.pms}',
      if (unos.energija != null)
        '${context.t('simp_energija')} ${unos.energija}',
      if (unos.san != null) '${context.t('simp_san')} ${unos.san} h',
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
    final jezik = context.read<PostavkeProvider>().jezik;
    final naslov = Prevodi.dohvati(jezik, 'hist_brisanje_naslov');
    final opis = Prevodi.dohvati(jezik, 'hist_brisanje_opis');
    final odustani = Prevodi.dohvati(jezik, 'hist_odustani');
    final obrisi = Prevodi.dohvati(jezik, 'hist_obrisi');

    final potvrda = await showDialog<bool>(
      context: context,
      builder: (kontekst) => AlertDialog(
        title: Text(naslov),
        content: Text(opis),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(kontekst, false),
            child: Text(odustani),
          ),
          TextButton(
            onPressed: () => Navigator.pop(kontekst, true),
            child: Text(obrisi),
          ),
        ],
      ),
    );
    if (potvrda == true) await provider.obrisi(unos);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HistorijaSimptomaProvider>();
    final jezik = context.watch<PostavkeProvider>().jezik;
    final tekstTema = Theme.of(context).textTheme;
    final formatMjeseca = DateFormat('MMMM yyyy', jezik.kod);
    final formatDana = DateFormat('EEEE, d. MMM', jezik.kod);

    return Scaffold(
      appBar: LunaAppBar(naslov: context.t('hist_naslov')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  tooltip: context.t('hist_prethodni_mjesec'),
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
                  tooltip: context.t('hist_sljedeci_mjesec'),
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
                          context.t('hist_prazno'),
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
                                            '${context.t('simp_raspolozenje')}: ${unos.raspolozenje}',
                                            style: tekstTema.bodyMedium,
                                          ),
                                        Text(
                                          _sazetak(context, unos),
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
                                    tooltip: context.t('hist_obrisi'),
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