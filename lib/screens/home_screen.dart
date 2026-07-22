import 'package:flutter/material.dart';

class MemeHomePage extends StatefulWidget {
  const MemeHomePage({super.key});

  @override
  State<MemeHomePage> createState() => _MemeHomePageState();
}

class _MemeHomePageState extends State<MemeHomePage> {
  int _memeLevel = 0;

  void _increaseMemeLevel() {
    setState(() {
      _memeLevel++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text(
              'Nível de Meme do Ambiente Docker:',
              style: TextStyle(fontSize: 18),
            ),
            Text(
              '$_memeLevel',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 20),
            if (_memeLevel > 5)
              const Text(
                '🚀 O DOCKER TÁ VOANDO MULEKE!',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.deepPurple),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _increaseMemeLevel,
        tooltip: 'Mais Memes',
        child: const Icon(Icons.rocket_launch),
      ),
    );
  }
}
