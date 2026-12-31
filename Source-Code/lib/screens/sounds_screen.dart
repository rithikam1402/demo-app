import 'package:flutter/material.dart';

class SoundsScreen extends StatelessWidget {
  const SoundsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Relaxing Sounds')),
      body: const Center(
        child: Text('Ambient soundscapes'),
      ),
    );
  }
}
