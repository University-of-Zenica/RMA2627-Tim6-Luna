import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/rute.dart';
import '../../core/widgets/luna_app_bar.dart';
import '../../core/widgets/luna_dugme.dart';
import '../../core/widgets/luna_kartica.dart';
import 'obavijesti_provider.dart';

class ObavijestiEkran extends StatelessWidget {
  const ObavijestiEkran({super.key});

  Future<void> _odaberiVrijeme(
    BuildContext context,
    ObavijestiProvider provider,
  ) async {
    final odabrano = await showTimePicker(
      context: context,
      initialTime: provider.vrijemePodsjetnika,
      helpText: 'Odaberi vrijeme dnevnog podsjetnika',
    );
    if (odabrano != null) {
      await provider.postaviVrijemePodsjetnika(odabrano);
    }
  }

  @override
  Widget build(BuildContext context) {
    final obavijesti = context.watch<ObavijestiProvider>();
    final tekstTema = Theme.of(context).textTheme;
    final sema = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: const LunaAppBar(naslov: 'Obavijesti i podsjetnici'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          LunaKartica(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.alarm_rounded, color: sema.primary),
              title: const Text('Moji podsjetnici'),
              subtitle: const Text('Terapija, kontracepcija i pregledi'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.pushNamed(context, Rute.podsjetnici),
            ),
          ),
          const SizedBox(height: 24),
          Text('Podsjetnici za ciklus', style: tekstTema.titleMedium),
          const SizedBox(height: 8),
          LunaKartica(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Početak menstruacije'),
                  subtitle: Text(
                    'Obavijesti me ${obavijesti.daniUnaprijed} dana prije očekivanog početka',
                  ),
                  value: obavijesti.podsjetnikCiklus,
                  onChanged: obavijesti.postaviPodsjetnikCiklus,
                ),
                if (obavijesti.podsjetnikCiklus) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Koliko dana unaprijed:',
                    style: tekstTema.bodySmall?.copyWith(
                      color: sema.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [1, 2, 3, 5].map((dani) {
                      return ChoiceChip(
                        label: Text(dani == 1 ? '1 dan' : '$dani dana'),
                        selected: obavijesti.daniUnaprijed == dani,
                        onSelected: (_) => obavijesti.postaviDaneUnaprijed(dani),
                      );
                    }).toList(),
                  ),
                ],
                const Divider(height: 24),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Plodni dani'),
                  subtitle: const Text('Obavijest na početku plodnog prozora'),
                  value: obavijesti.plodniDani,
                  onChanged: obavijesti.postaviPlodneDane,
                ),
                const Divider(height: 24),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Dan ovulacije'),
                  subtitle: const Text('Podsjetnik na procijenjeni dan ovulacije'),
                  value: obavijesti.ovulacija,
                  onChanged: obavijesti.postaviOvulaciju,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Dnevno praćenje', style: tekstTema.titleMedium),
          const SizedBox(height: 8),
          LunaKartica(
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Podsjetnik za unos simptoma'),
                  subtitle: const Text(
                    'Dnevni podsjetnik za bilježenje raspoloženja i simptoma',
                  ),
                  value: obavijesti.dnevniSimptomi,
                  onChanged: obavijesti.postaviDnevneSimptome,
                ),
                const Divider(height: 24),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.access_time_rounded,
                    color: sema.primary,
                  ),
                  title: const Text('Vrijeme podsjetnika'),
                  subtitle: const Text('Važi za sve dnevne obavijesti'),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: sema.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      obavijesti.formatiranoVrijeme,
                      style: tekstTema.titleMedium?.copyWith(
                        color: sema.onPrimaryContainer,
                      ),
                    ),
                  ),
                  onTap: () => _odaberiVrijeme(context, obavijesti),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          LunaDugme(
            tekst: 'Pošalji probnu obavijest',
            ikona: Icons.notifications_active_outlined,
            ispunjeno: false,
            onPressed: () async {
              await obavijesti.posaljiProbnuObavijest();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Probna obavijest stiže za 10 sekundi.'),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}