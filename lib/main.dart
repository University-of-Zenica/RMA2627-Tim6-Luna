import 'package:flutter/material.dart';

void main() {
  runApp(const LunaAplikacija());
}

class LunaAplikacija extends StatelessWidget {
  const LunaAplikacija({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Luna',
      debugShowCheckedModeBanner: false,
      home: const Scaffold(
        body: Center(child: Text('Luna')),
      ),
    );
  }
}