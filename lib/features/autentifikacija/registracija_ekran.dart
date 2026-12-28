import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/api/api_klijent.dart';
import '../../core/rute.dart';
import '../../core/utils/validacija.dart';
import '../../core/widgets/luna_app_bar.dart';
import '../../core/widgets/luna_dugme.dart';
import '../../core/widgets/luna_input_polje.dart';
import '../../core/widgets/luna_mjesec.dart';
import '../../core/widgets/luna_pozadina.dart';
import 'auth_provider.dart';
import '../../core/prevodi.dart';

class RegistracijaEkran extends StatefulWidget {
  const RegistracijaEkran({super.key});

  @override
  State<RegistracijaEkran> createState() => _RegistracijaEkranState();
}

class _RegistracijaEkranState extends State<RegistracijaEkran> {
  final _forma = GlobalKey<FormState>();
  final _ime = TextEditingController();
  final _email = TextEditingController();
  final _lozinka = TextEditingController();
  final _potvrda = TextEditingController();

  @override
  void dispose() {
    _ime.dispose();
    _email.dispose();
    _lozinka.dispose();
    _potvrda.dispose();
    super.dispose();
  }

  Future<void> _registruj() async {
    if (!_forma.currentState!.validate()) return;

    try {
      await context.read<AuthProvider>().registruj(
            _ime.text.trim(),
            _email.text.trim(),
            _lozinka.text,
          );
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, Rute.pocetna, (_) => false);
    } on ApiGreska catch (greska) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(greska.poruka)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final ucitava = context.watch<AuthProvider>().ucitava;
    final porukaPoklapanje = context.t('lozinke_ne_poklapaju');

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: LunaAppBar(naslov: context.t('registracija')),
      body: LunaPozadina(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _forma,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const LunaMjesec(velicina: 80),
                  const SizedBox(height: 16),
                  Text(context.t('registracija_naslov'), style: tema.textTheme.headlineMedium),
                  const SizedBox(height: 24),
                  LunaInputPolje(
                    labela: context.t('ime'),
                    ikona: Icons.person_outline_rounded,
                    controller: _ime,
                    validator: Validacija.ime,
                  ),
                  const SizedBox(height: 16),
                  LunaInputPolje(
                    labela: context.t('email'),
                    ikona: Icons.email_outlined,
                    controller: _email,
                    tip: TextInputType.emailAddress,
                    validator: Validacija.email,
                  ),
                  const SizedBox(height: 16),
                  LunaInputPolje(
                    labela: context.t('lozinka'),
                    ikona: Icons.lock_outline_rounded,
                    controller: _lozinka,
                    sakrijTekst: true,
                    validator: Validacija.lozinka,
                  ),
                  const SizedBox(height: 16),
                  LunaInputPolje(
                    labela: context.t('potvrdi_lozinku'),
                    ikona: Icons.lock_outline_rounded,
                    controller: _potvrda,
                    sakrijTekst: true,
                    validator: (v) =>
                        v != _lozinka.text ? porukaPoklapanje : null,
                  ),
                  const SizedBox(height: 24),
                  LunaDugme(
                    tekst: context.t('registruj_se'),
                    ucitava: ucitava,
                    onPressed: _registruj,
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: ucitava
                        ? null
                        : () => Navigator.pushReplacementNamed(
                              context,
                              Rute.prijava,
                            ),
                    child: Text(context.t('vec_imas_racun')),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}