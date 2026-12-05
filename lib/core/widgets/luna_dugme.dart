import 'package:flutter/material.dart';

class LunaDugme extends StatelessWidget {
  final String tekst;
  final VoidCallback? onPressed;
  final bool ucitava;
  final bool ispunjeno;
  final IconData? ikona;

  const LunaDugme({
    super.key,
    required this.tekst,
    required this.onPressed,
    this.ucitava = false,
    this.ispunjeno = true,
    this.ikona,
  });

  @override
  Widget build(BuildContext context) {
    final oblik = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    );
    final stil = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size.fromHeight(52)),
      shape: WidgetStatePropertyAll(oblik),
    );
    final akcija = ucitava ? null : onPressed;

    final sadrzaj = ucitava
        ? const SizedBox(
            height: 22,
            width: 22,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          )
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (ikona != null) ...[Icon(ikona, size: 20), const SizedBox(width: 8)],
              Text(tekst),
            ],
          );

    return ispunjeno
        ? FilledButton(onPressed: akcija, style: stil, child: sadrzaj)
        : OutlinedButton(onPressed: akcija, style: stil, child: sadrzaj);
  }
}