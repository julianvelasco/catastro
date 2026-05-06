import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/mapa_bloc.dart';
import '../bloc/mapa_event.dart';
import '../bloc/mapa_state.dart';
import '../../../predio/domain/entities/predio.dart';
import '../../../../core/constants/app_colors.dart';

class MapaCatastralPage extends StatefulWidget {
  const MapaCatastralPage({Key? key}) : super(key: key);

  @override
  _MapaCatastralPageState createState() => _MapaCatastralPageState();
}

class _MapaCatastralPageState extends State<MapaCatastralPage> {
  bool satellite = false;
  bool topo = false;
  bool igacBaseCatastralEnabled = true;
  List<Predio> _predios = [];

  final List<LatLng> _points = [];
  bool _polygonClosed = false;
  double _areaHa = 0.0;
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    // No necesitamos _loadPredios local si usamos el Bloc
  }

  List<LatLng> _getPointsFromPoligono(Map<String, dynamic>? poligono) {
    if (poligono == null) return [];
    try {
      final coordinates = poligono['coordinates'] as List;
      if (coordinates.isEmpty) return [];
      final firstRing = coordinates.first as List;
      return firstRing.map((c) {
        final pair = c as List;
        return LatLng(pair[1].toDouble(), pair[0].toDouble());
      }).toList();
    } catch (e) {
      return [];
    }
  }
    // Demo: crear algunos predios de ejemplo para mostrar en el mapa
    _predios = [
      Predio(id: '1', userId: 'u1', nombre: 'Finca La Esperanza', matricula: '001-123', codigoPredial: '0001-001-001', municipioId: '001', municipioNombre: 'Bogotá D.C.', vereda: 'Usaquén', direccion: 'Carrera 10 # 100', areaHectareas: 5.5, areaCatastralHectareas: 5.0, avaluoCatastral: 500000000, usoDeSuelo: 'agrícola', areaConstruida: 120, tieneConstrucciones: true, porcentajeBosque: 30, porcentajeAgricola: 60, porcentajeZonaAlta: 5, porcentajeAgua: 5, poligono: null, createdAt: DateTime.now(), updatedAt: DateTime.now()),
      Predio(id: '2', userId: 'u1', nombre: 'Predio Cajicá', matricula: '002-456', codigoPredial: '0002-002-002', municipioId: '25001', municipioNombre: 'Cundinamarca', vereda: 'Centro', direccion: 'Calle 5 # 10-20', areaHectareas: 2.0, areaCatastralHectareas: 1.8, avaluoCatastral: 300000000, usoDeSuelo: 'residencial', areaConstruida: 200, tieneConstrucciones: true, porcentajeBosque: 10, porcentajeAgricola: 20, porcentajeZonaAlta: 60, porcentajeAgua: 10, poligono: null, createdAt: DateTime.now(), updatedAt: DateTime.now()),
    ];
  }

  String _toGeoJson() {
    if (_points.isEmpty) return '';
    final coords = _points.map((p) => [p.longitude, p.latitude]).toList();
    final geo = {'type': 'Polygon', 'coordinates': [coords]};
    return jsonEncode(geo);
  }

  Future<void> _exportGeoJson() async {
    final json = _toGeoJson();
    if (json.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: json));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('GeoJSON copiado al portapapeles')));
    }
  }

  Future<void> _importGeoJson() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['geojson', 'json']);
    if (result == null || result.files.isEmpty) return;
    final path = result.files.single.path;
    if (path == null) return;
    try {
      final content = await File(path).readAsString();
      final data = jsonDecode(content) as Map<String, dynamic>;
      final rings = data['coordinates'] as List?;
      if (rings != null && rings.isNotEmpty) {
        final first = rings.first as List;
        final newPts = first.map((c) {
          final pair = c as List<dynamic>;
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
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error al leer GeoJSON')));
      }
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
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Capas'), const Icon(Icons.expand_more)]),
              SwitchListTile(title: const Text('Satélite'), value: satellite, onChanged: (v) => setSB(() => satellite = v)),
              SwitchListTile(title: const Text('Topográfico'), value: topo, onChanged: (v) => setSB(() => topo = v)),
              SwitchListTile(title: const Text('Base Catastral (IGAC)'), subtitle: const Text('Servicio Nacional 836'), value: igacBaseCatastralEnabled, onChanged: (v) => setSB(() => igacBaseCatastralEnabled = v)),
              SwitchListTile(title: const Text('Sentinel WMS'), value: false, onChanged: (v) {}),
            ]),
          );
        });
      },
    );
  }

  double _distanceMeters(LatLng a, LatLng b) {
    const R = 6371000.0;
    final dLat = (b.latitude - a.latitude) * (3.14159265358979323846 / 180.0);
    final dLon = (b.longitude - a.longitude) * (3.14159265358979323846 / 180.0);
    final lat1 = a.latitude * (3.14159265358979323846 / 180.0);
    final lat2 = b.latitude * (3.14159265358979323846 / 180.0);
    final hav = (math.sin(dLat / 2) * math.sin(dLat / 2)) + math.cos(lat1) * math.cos(lat2) * (math.sin(dLon / 2) * math.sin(dLon / 2));
    return 2 * R * math.asin(math.sqrt(hav));
  }

  double _computeArea(List<LatLng> pts) {
    if (pts.length < 3) return 0.0;
    final meanLat = pts.map((p) => p.latitude).reduce((a, b) => a + b) / pts.length;
    final coords = pts.map((p) => [p.longitude * (111320.0 * math.cos(meanLat * math.pi / 180.0)), p.latitude * 111320.0]).toList();
    double area = 0.0;
    for (int i = 0; i < coords.length; i++) {
      int j = (i + 1) % coords.length;
      area += coords[i][0] * coords[j][1] - coords[j][0] * coords[i][1];
    }
    area = area.abs() / 2.0;
    return area / 10000.0;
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

  void _showPredioInfo(Predio edificio) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(edificio.nombre, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Municipio: ${edificio.municipioNombre}'),
          Text('Vereda: ${edificio.vereda}'),
          Text('Área: ${edificio.areaHectareas} ha'),
          Text('Avalúo: \$${edificio.avaluoCatastral.toStringAsFixed(0)}'),
          Text('Uso: ${edificio.usoDeSuelo}'),
          const SizedBox(height: 16),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MapaBloc, MapaState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Mapa catastral'),
            actions: [
              IconButton(
                  icon: const Icon(Icons.my_location),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Geolocalización...')));
                  }),
              IconButton(icon: const Icon(Icons.layers), onPressed: _openLayersSheet),
            ],
          ),
          body: Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: LatLng(4.5, -74.25),
                  initialZoom: 12.0,
                  onTap: (pt, latlng) => _onTapLatLng(latlng),
                  onPositionChanged: (position, hasGesture) {
                    if (hasGesture && igacBaseCatastralEnabled) {
                      final bounds = position.bounds;
                      if (bounds != null) {
                        final bbox =
                            "${bounds.west},${bounds.south},${bounds.east},${bounds.north}";
                        context.read<MapaBloc>().add(CargarPrediosIgac(bbox));
                      }
                    }
                  },
                ),
                children: [
                  TileLayer(
                      urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                      subdomains: const ['a', 'b', 'c'],
                      userAgentPackageName: 'com.siscat.app'),
                  if (satellite)
                    TileLayer(
                        urlTemplate:
                            'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
                        userAgentPackageName: 'com.siscat.app'),
                  if (igacBaseCatastralEnabled)
                    TileLayer(
                        urlTemplate:
                            'https://mapas.igac.gov.co/server/rest/services/Catastro/Base_Catastral_Nacional/MapServer/tile/{z}/{y}/{x}',
                        userAgentPackageName: 'com.siscat.app',
                        opacity: 0.5),
                  
                  // Capa de Polígonos Oficiales IGAC
                  if (igacBaseCatastralEnabled)
                    PolygonLayer(
                      polygons: state.prediosIgac.map((p) {
                        return Polygon(
                          points: _getPointsFromPoligono(p.poligono),
                          color: AppColors.warning.withAlpha(80),
                          borderColor: AppColors.warning,
                          borderStrokeWidth: 1.5,
                          isFilled: true,
                        );
                      }).toList(),
                    ),

                  // Capa de Polígonos del Usuario
                  PolygonLayer(
                    polygons: state.predios.map((p) {
                      return Polygon(
                        points: _getPointsFromPoligono(p.poligono),
                        color: AppColors.primary.withAlpha(100),
                        borderColor: AppColors.primary,
                        borderStrokeWidth: 2.0,
                        isFilled: true,
                      );
                    }).toList(),
                  ),

                  // Dibujo manual actual
                  PolylineLayer(polylines: [
                    Polyline(points: _points, color: AppColors.accent, strokeWidth: 3)
                  ]),
                  if (_points.length >= 3)
                    PolygonLayer(polygons: [
                      Polygon(
                          points: _points,
                          color: AppColors.accent.withAlpha(60),
                          borderColor: AppColors.accent,
                          borderStrokeWidth: 2.0)
                    ]),
                  
                  MarkerLayer(markers: [
                    ..._points.map((p) => Marker(
                        point: p,
                        width: 12,
                        height: 12,
                        child: Container(
                            decoration: const BoxDecoration(
                                color: Colors.white, shape: BoxShape.circle, 
                                border: Border.fromBorderSide(BorderSide(color: AppColors.accent, width: 2)))))),
                  ]),
                ],
              ),
              if (state.status == MapaStatus.loading)
                const Positioned(
                  top: 10,
                  right: 10,
                  child: CircularProgressIndicator(),
                ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {
              setState(() {
                _points.clear();
                _polygonClosed = false;
                _areaHa = 0.0;
              });
            },
            label: Text(_polygonClosed 
              ? 'Área: ${_areaHa.toStringAsFixed(2)} ha' 
              : 'Reiniciar'),
            icon: const Icon(Icons.refresh),
            backgroundColor: AppColors.primary,
          ),
        );
      },
    );
  }
}