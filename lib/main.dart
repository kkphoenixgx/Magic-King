import 'package:flutter/material.dart';
import 'package:magic_king/screens/home_screen.dart';

void main() {
  runApp(const MagicKingApp());
}

class MagicKingApp extends StatelessWidget {
  const MagicKingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Magic King Memes',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.purple),
        useMaterial3: true,
      ),
      home: const MemeHomePage(),
    );
  }
}
