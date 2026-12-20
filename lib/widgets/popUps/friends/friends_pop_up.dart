import 'package:flutter/material.dart';

class FriendsPopUp extends StatefulWidget {
  const FriendsPopUp({super.key});

  @override
  State<FriendsPopUp> createState() => _FriendsPopUpState();
}

class _FriendsPopUpState extends State<FriendsPopUp> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text('FriendsPopUp works!'),
      ),
    );
  }
}