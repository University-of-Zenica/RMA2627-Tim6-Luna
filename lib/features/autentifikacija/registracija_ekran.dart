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

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const LunaAppBar(naslov: 'Registracija'),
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
                  Text('Napravi račun', style: tema.textTheme.headlineMedium),
                  const SizedBox(height: 24),
                  LunaInputPolje(
                    labela: 'Ime',
                    ikona: Icons.person_outline_rounded,
                    controller: _ime,
                    validator: Validacija.ime,
                  ),
                  const SizedBox(height: 16),
                  LunaInputPolje(
                    labela: 'Email',
                    ikona: Icons.email_outlined,
                    controller: _email,
                    tip: TextInputType.emailAddress,
                    validator: Validacija.email,
                  ),
                  const SizedBox(height: 16),
                  LunaInputPolje(
                    labela: 'Lozinka',
                    ikona: Icons.lock_outline_rounded,
                    controller: _lozinka,
                    sakrijTekst: true,
                    validator: Validacija.lozinka,
                  ),
                  const SizedBox(height: 16),
                  LunaInputPolje(
                    labela: 'Potvrdi lozinku',
                    ikona: Icons.lock_outline_rounded,
                    controller: _potvrda,
                    sakrijTekst: true,
                    validator: (v) =>
                        v != _lozinka.text ? 'Lozinke se ne poklapaju.' : null,
                  ),
                  const SizedBox(height: 24),
                  LunaDugme(
                    tekst: 'Registruj se',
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
                    child: const Text('Već imaš račun? Prijavi se'),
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