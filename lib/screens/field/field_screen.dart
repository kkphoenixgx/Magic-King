import 'package:flutter/material.dart';
import 'package:magic_king/core/game_mode.dart';

class FieldScreen extends StatefulWidget {
  
  final GameMode mode;

  const FieldScreen({
    super.key,
    required this.mode
  });

  @override
  State<FieldScreen> createState() => _FieldScreenState();
}

class _FieldScreenState extends State<FieldScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text('FieldScreen works!'),
      ),
    );
  }
}