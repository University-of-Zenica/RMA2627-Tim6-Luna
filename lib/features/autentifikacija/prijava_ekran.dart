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

class PrijavaEkran extends StatefulWidget {
  const PrijavaEkran({super.key});

  @override
  State<PrijavaEkran> createState() => _PrijavaEkranState();
}

class _PrijavaEkranState extends State<PrijavaEkran> {
  final _forma = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _lozinka = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _lozinka.dispose();
    super.dispose();
  }

  Future<void> _prijavi() async {
    if (!_forma.currentState!.validate()) return;

    try {
      await context.read<AuthProvider>().prijavi(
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

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: LunaAppBar(naslov: context.t('prijava')),
      body: LunaPozadina(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _forma,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const LunaMjesec(velicina: 90),
                  const SizedBox(height: 16),
                  Text(context.t('prijava_naslov'), style: tema.textTheme.headlineMedium),
                  const SizedBox(height: 24),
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
                  const SizedBox(height: 24),
                  LunaDugme(
                    tekst: context.t('prijavi_se'),
                    ucitava: ucitava,
                    onPressed: _prijavi,
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: ucitava
                        ? null
                        : () => Navigator.pushReplacementNamed(
                              context,
                              Rute.registracija,
                            ),
                    child: Text(context.t('nemas_racun')),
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