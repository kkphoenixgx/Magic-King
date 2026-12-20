import 'package:flutter/material.dart';

class ShopSceen extends StatefulWidget {
  const ShopSceen({super.key});

  @override
  State<ShopSceen> createState() => _ShopSceenState();
}

class _ShopSceenState extends State<ShopSceen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text('ShopSceen works!'),
      ),
    );
  }
}