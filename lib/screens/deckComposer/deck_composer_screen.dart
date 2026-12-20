import 'package:flutter/material.dart';

class DeckComposerScreen extends StatefulWidget {
  const DeckComposerScreen({super.key});

  @override
  State<DeckComposerScreen> createState() => _DeckComposerScreenState();
}

class _DeckComposerScreenState extends State<DeckComposerScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text('DeckComposerScreen works!'),
      ),
    );
  }
}