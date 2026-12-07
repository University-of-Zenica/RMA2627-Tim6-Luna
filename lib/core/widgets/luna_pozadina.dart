import 'package:flutter/material.dart';
import '../theme/luna_boje.dart';

/// Pozadina s blagim gradijentom i zvijezdama.
class LunaPozadina extends StatelessWidget {
  final Widget child;

  const LunaPozadina({super.key, required this.child});

  // Položaj (Alignment od -1 do 1) i veličina svake zvijezde
  static const _zvijezde = [
    (Alignment(-0.85, -0.9), 14.0),
    (Alignment(0.7, -0.8), 10.0),
    (Alignment(0.9, -0.4), 16.0),
    (Alignment(-0.9, -0.2), 9.0),
    (Alignment(0.8, 0.5), 12.0),
    (Alignment(-0.7, 0.7), 15.0),
  ];

  @override
  Widget build(BuildContext context) {
    final tamno = Theme.of(context).brightness == Brightness.dark;
    final sema = Theme.of(context).colorScheme;

    final List<Color> boje = tamno
        ? [sema.surface, sema.surfaceContainerHighest]
        : [LunaBoje.breskvaSvijetla, LunaBoje.pozadina, const Color(0xFFFFE3E8)];

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: boje,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          for (final z in _zvijezde)
            Align(
              alignment: z.$1,
              child: Icon(
                Icons.star_rounded,
                size: z.$2,
                color: LunaBoje.breskva.withAlpha(tamno ? 90 : 200),
              ),
            ),
          SafeArea(child: child),
        ],
      ),
    );
  }
}