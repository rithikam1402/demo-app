import 'package:flutter/material.dart';

class ColouringScreen extends StatelessWidget {
  const ColouringScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Colouring')),
      body: const Center(
        child: Text('Mandala colouring canvas'),
      ),
    );
  }
}
