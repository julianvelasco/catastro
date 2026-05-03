import 'package:flutter/material.dart';

class MapaWmtsScaffold extends StatefulWidget {
  const MapaWmtsScaffold({Key? key}) : super(key: key);
  @override
  _MapaWmtsScaffoldState createState() => _MapaWmtsScaffoldState();
}

class _MapaWmtsScaffoldState extends State<MapaWmtsScaffold> {
  bool igacWmsEnabled = false;
  bool sentinelWmsEnabled = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mapa WMTS Demo (2B.2)')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Escenario de integración WMTS/WMS (parcial)'),
            const SizedBox(height: 12),
            SwitchListTile(
              title: Text('IGAC WMTS/WMS'),
              value: igacWmsEnabled,
              onChanged: (v) {
                setState(() {
                  igacWmsEnabled = v;
                });
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('WMTS IGAC preparado para 2B')));
              },
            ),
            SwitchListTile(
              title: Text('Sentinel WMTS/WMS'),
              value: sentinelWmsEnabled,
              onChanged: (v) {
                setState(() {
                  sentinelWmsEnabled = v;
                });
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('WMTS Sentinel preparado para 2B')));
              },
            ),
            Expanded(
              child: Center(
                child: Text('Mapa WMTS real se implementará en 2B.2'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
