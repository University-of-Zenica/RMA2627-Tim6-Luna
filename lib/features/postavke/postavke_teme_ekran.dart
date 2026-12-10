import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/luna_tema.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/widgets/luna_app_bar.dart';
import '../../core/widgets/luna_kartica.dart';

class PostavkeTemeEkran extends StatelessWidget {
  const PostavkeTemeEkran({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final tekstTema = Theme.of(context).textTheme;

    return Scaffold(
      appBar: const LunaAppBar(naslov: 'Izgled i tema'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Režim prikaza', style: tekstTema.titleMedium),
          const SizedBox(height: 8),
          LunaKartica(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: Icon(
                themeProvider.jeTamna
                    ? Icons.dark_mode_rounded
                    : Icons.light_mode_rounded,
              ),
              title: const Text('Tamna tema'),
              subtitle: Text(
                themeProvider.jeTamna
                    ? 'Uključena tamna pozadina'
                    : 'Uključena svijetla pozadina',
              ),
              value: themeProvider.jeTamna,
              onChanged: (vrijednost) =>
                  themeProvider.promijeniRezimTeme(vrijednost),
            ),
          ),
          const SizedBox(height: 24),
          Text('Paleta boja', style: tekstTema.titleMedium),
          const SizedBox(height: 8),
          LunaKartica(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: LunaPaleta.values.map((paleta) {
                final odabrana = themeProvider.paleta == paleta;
                return GestureDetector(
                  onTap: () => themeProvider.promijeniPaletu(paleta),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: paleta.osnovnaBoja,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: odabrana
                                ? Theme.of(context).colorScheme.onSurface
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: odabrana
                            ? const Icon(Icons.check_rounded, color: Colors.white)
                            : null,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        paleta.naziv,
                        style: tekstTema.bodyMedium?.copyWith(
                          fontWeight:
                              odabrana ? FontWeight.w700 : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}