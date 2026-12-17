import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/rute.dart';
import '../../core/widgets/luna_app_bar.dart';
import '../../core/widgets/luna_dugme.dart';
import '../../core/widgets/luna_pozadina.dart';
import '../autentifikacija/auth_provider.dart';
import '../../core/prevodi.dart';

/// Privremena početna. U commitu 8 se zamjenjuje pravim dashboardom.
class PocetnaEkran extends StatelessWidget {
  const PocetnaEkran({super.key});

  @override
  Widget build(BuildContext context) {
    final korisnik = context.watch<AuthProvider>().korisnik;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: LunaAppBar(
        naslov: 'Luna',
        akcije: [
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => Navigator.pushNamed(context, Rute.postavke),
          ),
        ],
      ),
      body: LunaPozadina(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${context.t('zdravo')}, ${korisnik?.ime ?? ''}!',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 32),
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