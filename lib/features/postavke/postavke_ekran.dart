import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/postavke_provider.dart';
import '../../core/prevodi.dart';
import '../../core/rute.dart';
import '../../core/widgets/luna_app_bar.dart';
import '../../core/widgets/luna_kartica.dart';

class PostavkeEkran extends StatelessWidget {
  const PostavkeEkran({super.key});

  static const _naziviFonta = [
    'font_mali',
    'font_normalan',
    'font_veliki',
    'font_najveci',
  ];

  @override
  Widget build(BuildContext context) {
    final postavke = context.watch<PostavkeProvider>();
    final tekstTema = Theme.of(context).textTheme;

    return Scaffold(
      appBar: LunaAppBar(naslov: context.t('postavke')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(context.t('jezik'), style: tekstTema.titleMedium),
          const SizedBox(height: 8),
          LunaKartica(
            child: Wrap(
              spacing: 8,
              children: LunaJezik.values.map((jezik) {
                return ChoiceChip(
                  label: Text(jezik.naziv),
                  selected: postavke.jezik == jezik,
                  onSelected: (_) => postavke.promijeniJezik(jezik),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 24),
          Text(context.t('pristupacnost'), style: tekstTema.titleMedium),
          const SizedBox(height: 8),
          LunaKartica(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.t('velicina_teksta')),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: List.generate(PostavkeProvider.velicineFonta.length, (i) {
                    final faktor = PostavkeProvider.velicineFonta[i];
                    return ChoiceChip(
                      label: Text(context.t(_naziviFonta[i])),
                      selected: postavke.velicinaFonta == faktor,
                      onSelected: (_) => postavke.promijeniVelicinuFonta(faktor),
                    );
                  }),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          LunaKartica(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.contrast_rounded),
              title: Text(context.t('visoki_kontrast')),
              subtitle: Text(context.t('visoki_kontrast_opis')),
              value: postavke.visokiKontrast,
              onChanged: postavke.promijeniVisokiKontrast,
            ),
          ),
          const SizedBox(height: 24),
          LunaKartica(
            onTap: () => Navigator.pushNamed(context, Rute.postavkeTeme),
            child: Row(
              children: [
                const Icon(Icons.palette_outlined),
                const SizedBox(width: 12),
                Expanded(child: Text(context.t('izgled_tema'))),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        ],
      ),
    );
  }
}