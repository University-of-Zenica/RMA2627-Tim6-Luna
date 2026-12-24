import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/postavke_provider.dart';
import '../../core/prevodi.dart';
import '../../core/widgets/luna_app_bar.dart';
import '../../core/widgets/luna_kartica.dart';
import '../../core/widgets/luna_pozadina.dart';
import 'clanak.dart';
import 'clanci_provider.dart';

class ClanciEkran extends StatelessWidget {
  const ClanciEkran({super.key});

  static const List<String> _faze = [
    'sve',
    'menstrualna',
    'folikularna',
    'ovulacija',
    'lutealna',
  ];

  String _nazivFaze(BuildContext context, String faza) =>
      faza == 'sve' ? context.t('cl_sve') : context.t('faza_$faza');

  void _prikaziDetalje(BuildContext context, Clanak clanak) {
    final tema = Theme.of(context);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (kontekst) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                clanak.kategorija.toUpperCase(),
                style: tema.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: tema.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(clanak.naslov, style: tema.textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                '${clanak.vrijemeCitanja} ${kontekst.t('cl_min')}',
                style: tema.textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              Text(
                clanak.sadrzaj,
                style: tema.textTheme.bodyMedium?.copyWith(height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClanciProvider>();
    final jezikKod = context.watch<PostavkeProvider>().jezik.kod;
    final tema = Theme.of(context);
    final clanci = provider.clanci;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: LunaAppBar(naslov: context.t('cl_naslov')),
      body: LunaPozadina(
        child: Column(
          children: [
            const SizedBox(height: kToolbarHeight + 8),
            SizedBox(
              height: 48,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: _faze.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (kontekst, i) {
                  final faza = _faze[i];
                  return ChoiceChip(
                    label: Text(_nazivFaze(kontekst, faza)),
                    selected: provider.odabranaFaza == faza,
                    onSelected: (_) => provider.postaviFazu(faza),
                  );
                },
              ),
            ),
            if (provider.izKesa)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                child: Text(
                  context.t('cl_offline'),
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            Expanded(
              child: provider.ucitava && provider.svi.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: () => provider.ucitaj(jezik: jezikKod),
                      child: clanci.isEmpty
                          ? ListView(
                              padding: const EdgeInsets.all(24),
                              children: [
                                Text(
                                  context.t('cl_prazno'),
                                  textAlign: TextAlign.center,
                                  style: tema.textTheme.bodyMedium,
                                ),
                              ],
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: clanci.length,
                              itemBuilder: (kontekst, i) {
                                final clanak = clanci[i];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: LunaKartica(
                                    onTap: () =>
                                        _prikaziDetalje(kontekst, clanak),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                clanak.naslov,
                                                style: tema
                                                    .textTheme.titleMedium,
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                '${clanak.kategorija} • ${clanak.vrijemeCitanja} ${kontekst.t('cl_min')}',
                                                style:
                                                    tema.textTheme.bodySmall,
                                              ),
                                            ],
                                          ),
                                        ),
                                        const Icon(Icons.chevron_right_rounded),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}