import 'package:flutter/material.dart';

/// Pozadina s blagim gradijentom i zvijezdama, u boji odabrane palete.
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

    // Vrlo blaga nijansa primarne boje preko bijele.
    Color nijansa(int providnost) =>
        Color.alphaBlend(sema.primary.withAlpha(providnost), Colors.white);

    final List<Color> boje = tamno
        ? [sema.surface, sema.surfaceContainerHighest]
        : [nijansa(46), nijansa(14), nijansa(34)];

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
                color: sema.primary.withAlpha(tamno ? 90 : 110),
              ),
            ),
          SafeArea(child: child),
        ],
      ),
    );
  }
}