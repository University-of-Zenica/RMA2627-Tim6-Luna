import 'package:flutter/material.dart';
import '../../core/rute.dart';
import '../../core/widgets/luna_mjesec.dart';
import '../../core/widgets/luna_pozadina.dart';
import 'package:provider/provider.dart';
import '../autentifikacija/auth_provider.dart';

class SplashEkran extends StatefulWidget {
  const SplashEkran({super.key});

  @override
  State<SplashEkran> createState() => _SplashEkranState();
}

class _SplashEkranState extends State<SplashEkran> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (!mounted) return;
      final prijavljen = context.read<AuthProvider>().jePrijavljen;
      Navigator.pushReplacementNamed(
        context,
        prijavljen ? Rute.pocetna : Rute.dobrodoslica,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LunaPozadina(
        child: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 1200),
            builder: (context, vrijednost, child) =>
                Opacity(opacity: vrijednost, child: child),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const LunaMjesec(velicina: 120),
                const SizedBox(height: 24),
                Text(
                  'Luna',
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(fontSize: 44),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}