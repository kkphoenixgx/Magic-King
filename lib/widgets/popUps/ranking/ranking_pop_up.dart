import 'package:flutter/material.dart';

class RankingPopUp extends StatefulWidget {
  const RankingPopUp({super.key});

  @override
  State<RankingPopUp> createState() => _RankingPopUpState();
}

class _RankingPopUpState extends State<RankingPopUp> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text('RankingPopUp works!'),
      ),
    );
  }
}