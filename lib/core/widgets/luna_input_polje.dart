import 'package:flutter/material.dart';

class LunaInputPolje extends StatelessWidget {
  final TextEditingController? controller;
  final String labela;
  final IconData? ikona;
  final bool sakrijTekst;
  final TextInputType? tip;
  final String? Function(String?)? validator;

  const LunaInputPolje({
    super.key,
    required this.labela,
    this.controller,
    this.ikona,
    this.sakrijTekst = false,
    this.tip,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: sakrijTekst,
      keyboardType: tip,
      validator: validator,
      decoration: InputDecoration(
        labelText: labela,
        prefixIcon: ikona != null ? Icon(ikona) : null,
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}