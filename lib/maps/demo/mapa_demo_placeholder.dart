import 'package:flutter/material.dart';

class MapaDemoPlaceholder extends StatelessWidget {
  const MapaDemoPlaceholder({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mapa Demo 2B - Placeholder')),
      body: Center(
        child: Text(
          'Mapa demo para WMTS/WMS (placeholder). Se implementarán capas reales en 2B.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
