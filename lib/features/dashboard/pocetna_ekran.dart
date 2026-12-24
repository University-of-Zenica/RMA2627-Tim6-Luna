import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/postavke_provider.dart';
import '../../core/prevodi.dart';
import '../../core/rute.dart';
import '../../core/widgets/luna_app_bar.dart';
import '../../core/widgets/luna_dugme.dart';
import '../../core/widgets/luna_pozadina.dart';
import '../../data/modeli/ciklus.dart';
import '../../data/modeli/dnevni_unos.dart';
import '../../data/repozitoriji/ciklus_repozitorij.dart';
import '../autentifikacija/auth_provider.dart';
import '../clanci/clanci_provider.dart';
import '../profil/profil_provider.dart';
import 'dashboard_kartice.dart';
import 'dashboard_podaci.dart';

/// Glavni ekran: faza ciklusa, dani do menstruacije, plodni prozor,
/// brzi unos simptoma i savjet dana.
class PocetnaEkran extends StatefulWidget {
  const PocetnaEkran({super.key});

  @override
  State<PocetnaEkran> createState() => _PocetnaEkranState();
}

class _PocetnaEkranState extends State<PocetnaEkran> {
  final _repozitorij = CiklusRepozitorij();
  List<Ciklus> _ciklusi = [];
  DnevniUnos? _danasnjiUnos;
  bool _ucitano = false;

  @override
  void initState() {
    super.initState();
    _ucitaj();

        // Poslije prvog iscrtavanja, jer se provider ne smije mijenjati usred build-a.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final korisnik = context.read<AuthProvider>().korisnik;
      if (korisnik == null) return;

      final profil = context.read<ProfilProvider>();
      await profil.uskladiSaKorisnikom(
        id: korisnik.id,
        ime: korisnik.ime,
        email: korisnik.email,
      );
      await profil.ucitajSaServera();
    });
  }

  Future<void> _ucitaj() async {
    try {
      final ciklusi = await _repozitorij.dohvatiCikluse();
      final unos = await _repozitorij.dohvatiDnevniUnos(DateTime.now());
      if (!mounted) return;
      setState(() {
        _ciklusi = ciklusi;
        _danasnjiUnos = unos;
        _ucitano = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _ucitano = true);
    }
  }

  /// Otvara drugi ekran, a kad se vratimo, ponovo učitava podatke
  /// (jer je u kalendaru ili simptomima možda nešto uneseno).
  Future<void> _otvori(String ruta, {Object? argumenti}) async {
    await Navigator.pushNamed(context, ruta, arguments: argumenti);
    if (mounted) _ucitaj();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final auth = context.watch<AuthProvider>();
    final profil = context.watch<ProfilProvider>();
    final jezik = context.watch<PostavkeProvider>().jezik;
    final clanci = context.watch<ClanciProvider>();

    final podaci = DashboardPodaci.izracunaj(
      _ciklusi,
      duzinaCiklusa: profil.duzinaCiklusa,
    );
    final format = DateFormat('d. MMM', jezik.kod);
    final ime = auth.korisnik?.ime ?? profil.ime;
    final savjet = clanci.savjetDana(faza: podaci?.faza?.name);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: LunaAppBar(
        naslov: 'Luna',
        akcije: [
          IconButton(
            tooltip: context.t('cl_naslov'),
            icon: const Icon(Icons.menu_book_rounded),
            onPressed: () => _otvori(Rute.clanci),
          ),
          IconButton(
            tooltip: context.t('dash_profil'),
            icon: const Icon(Icons.person_outline_rounded),
            onPressed: () => _otvori(Rute.profil),
          ),
          IconButton(
            tooltip: context.t('postavke'),
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => _otvori(Rute.postavke),
          ),
        ],
      ),
      body: LunaPozadina(
        child: !_ucitano
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _ucitaj,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    20,
                    kToolbarHeight + 8,
                    20,
                    24,
                  ),
                  children: [
                    Text(
                      '${context.t('zdravo')}, $ime!',
                      style: tema.textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 16),
                    if (podaci == null)
                      PraznoStanjeKartica(naUnos: () => _otvori(Rute.kalendar))
                    else ...[
                      FazaKartica(podaci: podaci),
                      const SizedBox(height: 12),
                      PlodniProzorKartica(podaci: podaci, format: format),
                      const SizedBox(height: 8),
                      Text(
                        context.t('dash_procjena'),
                        style: tema.textTheme.bodySmall?.copyWith(
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    SimptomiKartica(
                      unos: _danasnjiUnos,
                      naTap: () => _otvori(
                        Rute.simptomi,
                        argumenti: DateTime.now(),
                      ),
                    ),
                    if (savjet != null) ...[
                      const SizedBox(height: 12),
                      SavjetKartica(
                        clanak: savjet,
                        naTap: () => _otvori(Rute.clanci),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: PrecacaKartica(
                            ikona: Icons.calendar_month_rounded,
                            naslov: context.t('dash_kalendar'),
                            naTap: () => _otvori(Rute.kalendar),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: PrecacaKartica(
                            ikona: Icons.insights_rounded,
                            naslov: context.t('an_naslov'),
                            naTap: () => _otvori(Rute.analitika),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: PrecacaKartica(
                            ikona: Icons.notifications_active_rounded,
                            naslov: context.t('dash_obavijesti'),
                            naTap: () => _otvori(Rute.obavijesti),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    LunaDugme(
                      tekst: context.t('odjavi_se'),
                      ispunjeno: false,
                      onPressed: () async {
                        await context.read<AuthProvider>().odjavi();
                        if (!context.mounted) return;
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          Rute.dobrodoslica,
                          (_) => false,
                        );
                      },
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}