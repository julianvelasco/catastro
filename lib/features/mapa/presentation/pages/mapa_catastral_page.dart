import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import 'dart:math' as math;

class MapaCatastralPage extends StatefulWidget {
  const MapaCatastralPage({Key? key}) : super(key: key);
  @override
  _MapaCatastralPageState createState() => _MapaCatastralPageState();
}

class _MapaCatastralPageState extends State<MapaCatastralPage> {
  // MVP 2A/2B scaffolding
  bool satellite = false;
  bool topo = false;
  bool igacWmsEnabled = false; // 2B scaffolding
  bool sentinelWmsEnabled = false; // 2B scaffolding

  final List<LatLng> _points = [];
  bool _polygonClosed = false;
  double _areaHa = 0.0;
  final MapController _mapController = MapController();

  String _toGeoJson() {
    if (_points.isEmpty) return '';
    final coords = _points.map((p) => [p.longitude, p.latitude]).toList();
    final geo = {
      'type': 'Polygon',
      'coordinates': [coords]
    };
    return jsonEncode(geo);
  }

  Future<void> _exportGeoJson() async {
    final json = _toGeoJson();
    if (json.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: json));
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('GeoJSON copiado al portapapeles')));
  }

  Future<void> _importGeoJson() async {
    final result = await FilePicker.platform.pickFiles(
        type: FileType.custom, allowedExtensions: ['geojson', 'json']);
    if (result == null) return;
    final path = result.files.single.path;
    if (path == null) return;
    final content = await File(path).readAsString();
    try {
      final data = jsonDecode(content) as Map<String, dynamic>;
      final rings = data['coordinates'] as List?;
      if (rings != null && rings.isNotEmpty) {
        final first = rings.first as List;
        final newPts = first.map((c) {
          final List<dynamic> pair = c as List<dynamic>;
          if (pair.length >= 2) {
            final lon = (pair[0] as num).toDouble();
            final lat = (pair[1] as num).toDouble();
            return LatLng(lat, lon);
          }
          return LatLng(0, 0);
        }).toList();
        setState(() {
          _points.clear();
          _points.addAll(newPts);
          _polygonClosed = newPts.length >= 3;
          _areaHa = _computeArea(newPts);
        });
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('GeoJSON importado')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Error al leer GeoJSON')));
    }
  }

  void _openLayersSheet() {
    showModalBottomSheet(
        context: context,
        builder: (ctx) {
          return StatefulBuilder(builder: (ctx, setSB) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [Text('Capas'), Icon(Icons.expand_more)]),
                SwitchListTile(
                    title: Text('Satélite'),
                    value: satellite,
                    onChanged: (v) {
                      setSB(() {
                        satellite = v;
                      });
                    }),
                SwitchListTile(
                    title: Text('Topográfico'),
                    value: topo,
                    onChanged: (v) {
                      setSB(() {
                        topo = v;
                      });
                    }),
                SwitchListTile(
                    title: Text('IGAC WMS'),
                    value: igacWmsEnabled,
                    onChanged: (v) {
                      setSB(() {
                        igacWmsEnabled = v;
                      });
                    }),
                SwitchListTile(
                    title: Text('Sentinel WMS'),
                    value: sentinelWmsEnabled,
                    onChanged: (v) {
                      setSB(() {
                        sentinelWmsEnabled = v;
                      });
                    }),
              ]),
            );
          });
        });
  }

  double _distanceMeters(LatLng a, LatLng b) {
    const R = 6371000.0;
    final dLat = (b.latitude - a.latitude) * (3.14159265358979323846 / 180.0);
    final dLon = (b.longitude - a.longitude) * (3.14159265358979323846 / 180.0);
    final lat1 = a.latitude * (3.14159265358979323846 / 180.0);
    final lat2 = b.latitude * (3.14159265358979323846 / 180.0);
    final hav = (math.sin(dLat / 2) * math.sin(dLat / 2)) +
        math.cos(lat1) *
            math.cos(lat2) *
            (math.sin(dLon / 2) * math.sin(dLon / 2));
    final dist = 2 * R * math.asin(math.sqrt(hav));
    return dist;
  }

  double _computeArea(List<LatLng> pts) {
    if (pts.length < 3) return 0.0;
    final meanLat =
        pts.map((p) => p.latitude).reduce((a, b) => a + b) / pts.length;
    final coords = pts
        .map((p) => [
              p.longitude * (111320.0 * math.cos(meanLat * math.pi / 180.0)),
              p.latitude * 111320.0
            ])
        .toList();
    double area = 0.0;
    for (int i = 0; i < coords.length; i++) {
      int j = (i + 1) % coords.length;
      area += coords[i][0] * coords[j][1] - coords[j][0] * coords[i][1];
    }
    area = area.abs() / 2.0;
    return area / 10000.0; // ha
  }

  void _onTapLatLng(LatLng latlng) {
    if (_polygonClosed) return;
    if (_points.length >= 3 && _distanceMeters(_points.first, latlng) < 15) {
      _points.add(latlng);
      _polygonClosed = true;
      _areaHa = _computeArea(_points);
    } else {
      _points.add(latlng);
      _areaHa = _computeArea(_points);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mapa catastral'), actions: [
        IconButton(icon: Icon(Icons.layers), onPressed: _openLayersSheet),
      ]),
      body: FlutterMap(
        options: MapOptions(
            initialCenter: LatLng(4.5, -74.25),
            initialZoom: 12.0,
            onTap: (pt, latlng) => _onTapLatLng(latlng)),
        children: [
          TileLayer(
              urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.siscat.app'),
          if (satellite)
            TileLayer(
                urlTemplate:
                    'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
                userAgentPackageName: 'com.siscat.app'),
          if (topo)
            TileLayer(
                urlTemplate: 'https://{s}.tile.opentopomap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.siscat.app'),
          MarkerLayer(
              markers: _points
                  .map((p) => Marker(
                      point: p,
                      width: 8,
                      height: 8,
                      child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                              color: Colors.blue, shape: BoxShape.circle))))
                  .toList()),
          PolylineLayer(polylines: [
            Polyline(points: _points, color: Colors.blue, strokeWidth: 2.5)
          ]),
          if (_points.length >= 3)
            PolygonLayer(polygons: [
              Polygon(
                  points: _points,
                  color: Colors.blue.withValues(alpha: 0.2),
                  borderColor: Colors.blue,
                  borderStrokeWidth: 2.0)
            ]),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          setState(() => _points.clear());
          _polygonClosed = false;
          _areaHa = 0.0;
        },
        label: const Text('Reiniciar'),
        icon: const Icon(Icons.refresh),
      ),
    );
  }
}
