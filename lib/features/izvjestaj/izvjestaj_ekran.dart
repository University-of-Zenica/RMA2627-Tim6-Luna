import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import '../../core/postavke_provider.dart';
import '../../core/prevodi.dart';
import '../../core/widgets/luna_app_bar.dart';
import '../../core/widgets/luna_dugme.dart';
import '../../core/widgets/luna_kartica.dart';
import '../../core/widgets/luna_pozadina.dart';
import '../../data/modeli/ciklus.dart';
import '../../data/repozitoriji/ciklus_repozitorij.dart';
import '../profil/profil_provider.dart';
import 'izvjestaj_servis.dart';

class IzvjestajEkran extends StatefulWidget {
  const IzvjestajEkran({super.key});

  @override
  State<IzvjestajEkran> createState() => _IzvjestajEkranState();
}

class _IzvjestajEkranState extends State<IzvjestajEkran> {
  List<Ciklus>? _ciklusi;
  bool _radi = false;

  @override
  void initState() {
    super.initState();
    _ucitaj();
  }

  Future<void> _ucitaj() async {
    final ciklusi = await CiklusRepozitorij().dohvatiCikluse();
    if (!mounted) return;
    setState(() => _ciklusi = ciklusi);
  }

  /// Prevod za kod koji se izvršava van build metode (nakon await).
  String _tekst(String kljuc) =>
      Prevodi.dohvati(context.read<PostavkeProvider>().jezik, kljuc);

  Future<void> _pokreni(Future<void> Function(Uint8List pdf) akcija) async {
    final profil = context.read<ProfilProvider>();
    final ciklusi = _ciklusi ?? [];

    setState(() => _radi = true);
    try {
      final fontovi = await IzvjestajServis.ucitajFontove();
      final pdf = await IzvjestajServis.napravi(
        ime: profil.ime,
        email: profil.email,
        ciklusi: ciklusi,
        duzinaCiklusa: profil.duzinaCiklusa,
        osnovni: fontovi.osnovni,
        podebljani: fontovi.podebljani,
      );
      await akcija(pdf);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_tekst('iz_greska'))),
      );
    } finally {
      if (mounted) setState(() => _radi = false);
    }
  }

  Future<void> _pregled() => _pokreni(
        (pdf) => Printing.layoutPdf(
          name: 'luna-izvjestaj.pdf',
          onLayout: (_) async => pdf,
        ),
      );

  Future<void> _podijeli() => _pokreni(
        (pdf) => Printing.sharePdf(bytes: pdf, filename: 'luna-izvjestaj.pdf'),
      );

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final ciklusi = _ciklusi;
    final imaCikluse = ciklusi != null && ciklusi.isNotEmpty;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: LunaAppBar(naslov: context.t('iz_naslov')),
      body: LunaPozadina(
        child: ciklusi == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(
                  20,
                  kToolbarHeight + 8,
                  20,
                  24,
                ),
                children: [
                  LunaKartica(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.picture_as_pdf_rounded,
                          size: 40,
                          color: tema.colorScheme.primary,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          context.t('iz_opis'),
                          style: tema.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          context.t('iz_jezik'),
                          style: tema.textTheme.bodySmall?.copyWith(
                            color: tema.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        if (!imaCikluse) ...[
                          const SizedBox(height: 12),
                          Text(
                            context.t('iz_prazno'),
                            style: tema.textTheme.bodyMedium?.copyWith(
                              color: tema.colorScheme.error,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  LunaDugme(
                    tekst: context.t('iz_podijeli'),
                    ikona: Icons.ios_share_rounded,
                    ucitava: _radi,
                    onPressed: imaCikluse ? _podijeli : null,
                  ),
                  const SizedBox(height: 12),
                  LunaDugme(
                    tekst: context.t('iz_pregled'),
                    ikona: Icons.print_rounded,
                    ispunjeno: false,
                    onPressed: imaCikluse && !_radi ? _pregled : null,
                  ),
                ],
              ),
      ),
    );
  }
}