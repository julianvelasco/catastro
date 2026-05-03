import 'package:flutter/material.dart';

class MapaDemoPage extends StatefulWidget {
  const MapaDemoPage({Key? key}) : super(key: key);
  @override
  _MapaDemoPageState createState() => _MapaDemoPageState();
}

class _MapaDemoPageState extends State<MapaDemoPage> {
  bool igacWmsEnabled = false;
  bool sentinelWmsEnabled = false;

  void _toggleIGAC(bool v) {
    setState(() => igacWmsEnabled = v);
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('WMTS IGAC preparado para 2B')));
  }

  void _toggleSentinel(bool v) {
    setState(() => sentinelWmsEnabled = v);
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('WMTS Sentinel preparado para 2B')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mapa Demo 2B')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Mapa demo para WMTS/WMS (2B)'),
            SwitchListTile(
              title: Text('IGAC WMTS/WMS'),
              value: igacWmsEnabled,
              onChanged: (v) => _toggleIGAC(v),
            ),
            SwitchListTile(
              title: Text('Sentinel WMTS/WMS'),
              value: sentinelWmsEnabled,
              onChanged: (v) => _toggleSentinel(v),
            ),
            Expanded(
              child:
                  Center(child: Text('Mapa real WMTS/WMS se integrará en 2B.')),
            ),
          ],
        ),
      ),
    );
  }
}
