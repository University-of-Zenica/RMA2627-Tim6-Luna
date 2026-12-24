import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/prevodi.dart';
import '../../core/rute.dart';
import '../../core/widgets/luna_app_bar.dart';
import '../../core/widgets/luna_dugme.dart';
import '../../core/widgets/luna_input_polje.dart';
import '../../core/widgets/luna_kartica.dart';
import 'profil_provider.dart';

class ProfilEkran extends StatefulWidget {
  const ProfilEkran({super.key});

  @override
  State<ProfilEkran> createState() => _ProfilEkranState();
}

class _ProfilEkranState extends State<ProfilEkran> {
  final _formaKljuc = GlobalKey<FormState>();
  late TextEditingController _imeKontroler;
  late TextEditingController _emailKontroler;
  late int _duzinaCiklusa;
  late int _trajanjeMenstruacije;
  bool _cuvanjeUToku = false;

  @override
  void initState() {
    super.initState();
    final profil = context.read<ProfilProvider>();
    _imeKontroler = TextEditingController(text: profil.ime);
    _emailKontroler = TextEditingController(text: profil.email);
    _duzinaCiklusa = profil.duzinaCiklusa;
    _trajanjeMenstruacije = profil.trajanjeMenstruacije;
  }

  @override
  void dispose() {
    _imeKontroler.dispose();
    _emailKontroler.dispose();
    super.dispose();
  }

  Future<void> _sacuvaj(String porukaSacuvano) async {
    if (!(_formaKljuc.currentState?.validate() ?? false)) return;

    setState(() => _cuvanjeUToku = true);
    await context.read<ProfilProvider>().sacuvajProfil(
          ime: _imeKontroler.text,
          email: _emailKontroler.text,
          duzinaCiklusa: _duzinaCiklusa,
          trajanjeMenstruacije: _trajanjeMenstruacije,
        );
    if (!mounted) return;
    setState(() => _cuvanjeUToku = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(porukaSacuvano)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profil = context.watch<ProfilProvider>();
    final sema = Theme.of(context).colorScheme;
    final tekstTema = Theme.of(context).textTheme;
    final imeGreska = context.t('prof_ime_greska');
    final emailGreska = context.t('prof_email_greska');
    final porukaSacuvano = context.t('prof_sacuvano');
    final dana = context.t('prof_dana');

    return Scaffold(
      appBar: LunaAppBar(
        naslov: context.t('prof_naslov'),
        akcije: [
          IconButton(
            tooltip: context.t('izgled_tema'),
            icon: const Icon(Icons.palette_outlined),
            onPressed: () => Navigator.pushNamed(context, Rute.postavkeTeme),
          ),
        ],
      ),
      body: Form(
        key: _formaKljuc,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 42,
                    backgroundColor: sema.primaryContainer,
                    child: Text(
                      profil.inicijal,
                      style: tekstTema.headlineMedium?.copyWith(
                        color: sema.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(profil.ime, style: tekstTema.titleLarge),
                  Text(
                    profil.email,
                    style: tekstTema.bodyMedium?.copyWith(
                      color: sema.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(context.t('prof_licni_podaci'), style: tekstTema.titleMedium),
            const SizedBox(height: 8),
            LunaKartica(
              child: Column(
                children: [
                  LunaInputPolje(
                    controller: _imeKontroler,
                    labela: context.t('prof_ime_label'),
                    ikona: Icons.person_outline_rounded,
                    validator: (vrijednost) {
                      if (vrijednost == null || vrijednost.trim().isEmpty) {
                        return imeGreska;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  LunaInputPolje(
                    controller: _emailKontroler,
                    labela: context.t('prof_email_label'),
                    ikona: Icons.email_outlined,
                    tip: TextInputType.emailAddress,
                    validator: (vrijednost) {
                      if (vrijednost == null || !vrijednost.contains('@')) {
                        return emailGreska;
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(context.t('prof_parametri'), style: tekstTema.titleMedium),
            const SizedBox(height: 8),
            LunaKartica(
              child: Column(
                children: [
                  _BrojacRed(
                    naslov: context.t('prof_duzina_ciklusa'),
                    vrijednost: '$_duzinaCiklusa $dana',
                    naMinus: _duzinaCiklusa > 20
                        ? () => setState(() => _duzinaCiklusa--)
                        : null,
                    naPlus: _duzinaCiklusa < 45
                        ? () => setState(() => _duzinaCiklusa++)
                        : null,
                  ),
                  const Divider(height: 24),
                  _BrojacRed(
                    naslov: context.t('prof_trajanje_menstruacije'),
                    vrijednost: '$_trajanjeMenstruacije $dana',
                    naMinus: _trajanjeMenstruacije > 2
                        ? () => setState(() => _trajanjeMenstruacije--)
                        : null,
                    naPlus: _trajanjeMenstruacije < 10
                        ? () => setState(() => _trajanjeMenstruacije++)
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            LunaDugme(
              tekst: context.t('prof_sacuvaj'),
              ikona: Icons.check_rounded,
              ucitava: _cuvanjeUToku,
              onPressed: () => _sacuvaj(porukaSacuvano),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrojacRed extends StatelessWidget {
  final String naslov;
  final String vrijednost;
  final VoidCallback? naMinus;
  final VoidCallback? naPlus;

  const _BrojacRed({
    required this.naslov,
    required this.vrijednost,
    required this.naMinus,
    required this.naPlus,
  });

  @override
  Widget build(BuildContext context) {
    final tekstTema = Theme.of(context).textTheme;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(naslov, style: tekstTema.bodyLarge),
              const SizedBox(height: 2),
              Text(vrijednost, style: tekstTema.titleMedium),
            ],
          ),
        ),
        IconButton.outlined(
          onPressed: naMinus,
          icon: const Icon(Icons.remove_rounded),
        ),
        const SizedBox(width: 8),
        IconButton.outlined(
          onPressed: naPlus,
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    );
  }
}