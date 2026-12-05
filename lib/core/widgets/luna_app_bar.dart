import 'package:flutter/material.dart';

class LunaAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String naslov;
  final List<Widget>? akcije;

  const LunaAppBar({super.key, required this.naslov, this.akcije});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(naslov),
      centerTitle: true,
      elevation: 0,
      backgroundColor: Colors.transparent,
      actions: akcije,
    );
  }
}