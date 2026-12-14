import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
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

  Future<void> _sacuvaj() async {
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
      const SnackBar(content: Text('Podaci profila su uspješno sačuvani.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profil = context.watch<ProfilProvider>();
    final sema = Theme.of(context).colorScheme;
    final tekstTema = Theme.of(context).textTheme;

    return Scaffold(
      appBar: LunaAppBar(
        naslov: 'Moj profil',
        akcije: [
          IconButton(
            tooltip: 'Izgled i tema',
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
            Text('Lični podaci', style: tekstTema.titleMedium),
            const SizedBox(height: 8),
            LunaKartica(
              child: Column(
                children: [
                  LunaInputPolje(
                    controller: _imeKontroler,
                    labela: 'Ime i prezime',
                    ikona: Icons.person_outline_rounded,
                    validator: (vrijednost) {
                      if (vrijednost == null || vrijednost.trim().isEmpty) {
                        return 'Unesi ime';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  LunaInputPolje(
                    controller: _emailKontroler,
                    labela: 'Email adresa',
                    ikona: Icons.email_outlined,
                    tip: TextInputType.emailAddress,
                    validator: (vrijednost) {
                      if (vrijednost == null || !vrijednost.contains('@')) {
                        return 'Unesi ispravan email';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text('Parametri ciklusa', style: tekstTema.titleMedium),
            const SizedBox(height: 8),
            LunaKartica(
              child: Column(
                children: [
                  _BrojacRed(
                    naslov: 'Prosječna dužina ciklusa',
                    vrijednost: '$_duzinaCiklusa dana',
                    naMinus: _duzinaCiklusa > 20
                        ? () => setState(() => _duzinaCiklusa--)
                        : null,
                    naPlus: _duzinaCiklusa < 45
                        ? () => setState(() => _duzinaCiklusa++)
                        : null,
                  ),
                  const Divider(height: 24),
                  _BrojacRed(
                    naslov: 'Trajanje menstruacije',
                    vrijednost: '$_trajanjeMenstruacije dana',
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
              tekst: 'Sačuvaj izmjene',
              ikona: Icons.check_rounded,
              ucitava: _cuvanjeUToku,
              onPressed: _sacuvaj,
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