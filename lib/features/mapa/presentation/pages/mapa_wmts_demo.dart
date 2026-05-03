import 'package:flutter/material.dart';

class MapaWmtsDemoPage extends StatelessWidget {
  const MapaWmtsDemoPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Mapa WMTS/WMS Demo')),
      body: Center(
        child: Text(
          'Este es un placeholder para la integración WMTS/WMS. Se implementará en la versión 2B.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
