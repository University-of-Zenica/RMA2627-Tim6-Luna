import 'package:flutter/material.dart';

class LunaKartica extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  const LunaKartica({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final sema = Theme.of(context).colorScheme;
    final oblik = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: BorderSide(color: sema.outlineVariant),
    );

    return Card(
      elevation: 0,
      color: sema.surfaceContainerLow,
      shape: oblik,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}