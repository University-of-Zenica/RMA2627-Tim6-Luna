import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/prevodi.dart';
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
    final naslov = context.t('ob_vrijeme_podsjetnika');
    final satiLabel = context.t('ob_sati_label');
    final minuteLabel = context.t('ob_minute_label');
    final otkazi = context.t('ob_otkazi');
    final spremi = context.t('ob_spremi');

    final satiController = TextEditingController(
      text: provider.vrijemePodsjetnika.hour.toString().padLeft(2, '0'),
    );
    final minuteController = TextEditingController(
      text: provider.vrijemePodsjetnika.minute.toString().padLeft(2, '0'),
    );

    final odabrano = await showDialog<TimeOfDay>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(naslov),
        content: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: TextField(
                controller: satiController,
                keyboardType: TextInputType.number,
                maxLength: 2,
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  labelText: satiLabel,
                  counterText: '',
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                ':',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: TextField(
                controller: minuteController,
                keyboardType: TextInputType.number,
                maxLength: 2,
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  labelText: minuteLabel,
                  counterText: '',
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(otkazi),
          ),
          FilledButton(
            onPressed: () {
              final h = int.tryParse(satiController.text) ?? -1;
              final m = int.tryParse(minuteController.text) ?? -1;
              if (h >= 0 && h <= 23 && m >= 0 && m <= 59) {
                Navigator.pop(context, TimeOfDay(hour: h, minute: m));
              }
            },
            child: Text(spremi),
          ),
        ],
      ),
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
    final probnaPoruka = context.t('ob_probna_poruka');

    return Scaffold(
      appBar: LunaAppBar(naslov: context.t('ob_naslov')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          LunaKartica(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.alarm_rounded, color: sema.primary),
              title: Text(context.t('ob_moji_podsjetnici')),
              subtitle: Text(context.t('ob_moji_podsjetnici_opis')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.pushNamed(context, Rute.podsjetnici),
            ),
          ),
          const SizedBox(height: 24),
          Text(context.t('ob_sekcija_ciklus'), style: tekstTema.titleMedium),
          const SizedBox(height: 8),
          LunaKartica(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.t('ob_pocetak_menstruacije')),
                  subtitle: Text(
                    context
                        .t('ob_dana_prije_opis')
                        .replaceAll('{dani}', '${obavijesti.daniUnaprijed}'),
                  ),
                  value: obavijesti.podsjetnikCiklus,
                  onChanged: obavijesti.postaviPodsjetnikCiklus,
                ),
                if (obavijesti.podsjetnikCiklus) ...[
                  const SizedBox(height: 8),
                  Text(
                    context.t('ob_koliko_dana_unaprijed'),
                    style: tekstTema.bodySmall?.copyWith(
                      color: sema.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [1, 2, 3, 5].map((dani) {
                      final oznaka = dani == 1
                          ? context.t('ob_1_dan')
                          : context
                              .t('ob_n_dana')
                              .replaceAll('{dani}', '$dani');
                      return ChoiceChip(
                        label: Text(oznaka),
                        selected: obavijesti.daniUnaprijed == dani,
                        onSelected: (_) => obavijesti.postaviDaneUnaprijed(dani),
                      );
                    }).toList(),
                  ),
                ],
                const Divider(height: 24),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.t('ob_plodni_dani')),
                  subtitle: Text(context.t('ob_plodni_dani_opis')),
                  value: obavijesti.plodniDani,
                  onChanged: obavijesti.postaviPlodneDane,
                ),
                const Divider(height: 24),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.t('ob_dan_ovulacije')),
                  subtitle: Text(context.t('ob_dan_ovulacije_opis')),
                  value: obavijesti.ovulacija,
                  onChanged: obavijesti.postaviOvulaciju,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(context.t('ob_sekcija_dnevno'), style: tekstTema.titleMedium),
          const SizedBox(height: 8),
          LunaKartica(
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.t('ob_dnevni_simptomi')),
                  subtitle: Text(context.t('ob_dnevni_simptomi_opis')),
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
                  title: Text(context.t('ob_vrijeme_podsjetnika')),
                  subtitle: Text(context.t('ob_vrijeme_podsjetnika_opis')),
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
            tekst: context.t('ob_probna_dugme'),
            ikona: Icons.notifications_active_outlined,
            ispunjeno: false,
            onPressed: () async {
              await obavijesti.posaljiProbnuObavijest();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(probnaPoruka),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}