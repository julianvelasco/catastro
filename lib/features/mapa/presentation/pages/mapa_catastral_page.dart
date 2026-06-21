import 'dart:convert';
import 'package:uuid/uuid.dart';
import 'dart:io';
import 'dart:math' as math;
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
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/domain/entities/user.dart';
import '../../../predio/presentation/bloc/predio_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';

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
    _loadPrediosDemo();
  }

  void _loadPrediosDemo() {
    _predios = [
      Predio(id: '1', userId: 'u1', nombre: 'Finca La Esperanza', matricula: '001-123', codigoPredial: '0001-001-001', municipioId: '001', municipioNombre: 'Bogotá D.C.', vereda: 'Usaquén', direccion: 'Carrera 10 # 100', areaHectareas: 5.5, areaCatastralHectareas: 5.0, avaluoCatastral: 500000000, usoDeSuelo: 'agrícola', areaConstruida: 120, tieneConstrucciones: true, porcentajeBosque: 30, porcentajeAgricola: 60, porcentajeZonaAlta: 5, porcentajeAgua: 5, poligono: null, createdAt: DateTime.now(), updatedAt: DateTime.now()),
      Predio(id: '2', userId: 'u1', nombre: 'Predio Cajicá', matricula: '002-456', codigoPredial: '0002-002-002', municipioId: '25001', municipioNombre: 'Cundinamarca', vereda: 'Centro', direccion: 'Calle 5 # 10-20', areaHectareas: 2.0, areaCatastralHectareas: 1.8, avaluoCatastral: 300000000, usoDeSuelo: 'residencial', areaConstruida: 200, tieneConstrucciones: true, porcentajeBosque: 10, porcentajeAgricola: 20, porcentajeZonaAlta: 60, porcentajeAgua: 10, poligono: null, createdAt: DateTime.now(), updatedAt: DateTime.now()),
    ];
  }

  List<LatLng> _getPointsFromPoligono(Map<String, dynamic>? poligono) {
    if (poligono == null) return [];
    try {
      final coordinates = poligono['coordinates'] as List?;
      if (coordinates == null || coordinates.isEmpty) return [];
      final firstRing = coordinates.first as List;
      return firstRing.map((c) {
        final pair = c as List;
        return LatLng(pair[1].toDouble(), pair[0].toDouble());
      }).toList();
    } catch (e) {
      return [];
    }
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

  LatLng? _getCentroidFromPoligono(Map<String, dynamic>? poligono) {
    final pts = _getPointsFromPoligono(poligono);
    if (pts.isEmpty) return null;
    final avgLat = pts.map((p) => p.latitude).reduce((a, b) => a + b) / pts.length;
    final avgLng = pts.map((p) => p.longitude).reduce((a, b) => a + b) / pts.length;
    return LatLng(avgLat, avgLng);
  }

  void _showIgacPredioInfo(Predio edificio) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.4,
        minChildSize: 0.2,
        maxChildSize: 0.7,
        expand: false,
        builder: (ctx, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.account_balance, color: AppColors.warning, size: 28),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      edificio.nombre,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Chip(
                label: const Text('Oficial IGAC'),
                backgroundColor: AppColors.warning.withAlpha(50),
                avatar: const Icon(Icons.verified, size: 16, color: AppColors.warning),
              ),
              const Divider(height: 24),
              _infoRow('Código Predial', edificio.codigoPredial),
              _infoRow('Matrícula', edificio.matricula),
              _infoRow('Municipio', edificio.municipioNombre),
              _infoRow('Vereda', edificio.vereda),
              _infoRow('Dirección', edificio.direccion),
              _infoRow('Área', '${edificio.areaHectareas} ha'),
              _infoRow('Avalúo', '\$${edificio.avaluoCatastral.toStringAsFixed(0)}'),
              _infoRow('Uso de Suelo', edificio.usoDeSuelo),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _adoptarPredio(edificio);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  icon: const Icon(Icons.add_circle_outline),
                  label: const Text('Adoptar este Predio'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Predio? _findPredioAtPoint(LatLng point, List<Predio> predios) {
    for (final p in predios) {
      final pts = _getPointsFromPoligono(p.poligono);
      if (pts.isEmpty) continue;
      if (_pointInPolygon(point, pts)) {
        return p;
      }
    }
    return null;
  }

  bool _pointInPolygon(LatLng point, List<LatLng> polygon) {
    bool inside = false;
    for (int i = 0, j = polygon.length - 1; i < polygon.length; j = i++) {
      final xi = polygon[i].longitude, yi = polygon[i].latitude;
      final xj = polygon[j].longitude, yj = polygon[j].latitude;
      if (((yi > point.latitude) != (yj > point.latitude)) &&
          (point.longitude < (xj - xi) * (point.latitude - yi) / (yj - yi) + xi)) {
        inside = !inside;
      }
    }
    return inside;
  }

  String? _getCurrentUserId() {
    final stateBloc = context.read<AuthBloc>().state;
    if (stateBloc is Authenticated) {
      return stateBloc.user.id;
    }
    return null;
  }

  void _adoptarPredio(Predio igacPredio) async {
    final userId = _getCurrentUserId();
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Inicia sesión para adoptar predios IGAC')),
      );
      return;
    }
    final newPredio = Predio(
      id: Uuid().v4(),
      userId: userId,
      nombre: igacPredio.nombre,
      matricula: igacPredio.matricula,
      codigoPredial: igacPredio.codigoPredial,
      municipioId: igacPredio.municipioId,
      municipioNombre: igacPredio.municipioNombre,
      vereda: igacPredio.vereda,
      direccion: igacPredio.direccion,
      areaHectareas: igacPredio.areaHectareas,
      areaCatastralHectareas: igacPredio.areaCatastralHectareas,
      avaluoCatastral: igacPredio.avaluoCatastral,
      usoDeSuelo: igacPredio.usoDeSuelo,
      areaConstruida: igacPredio.areaConstruida,
      tieneConstrucciones: igacPredio.tieneConstrucciones,
      porcentajeBosque: igacPredio.porcentajeBosque,
      porcentajeAgricola: igacPredio.porcentajeAgricola,
      porcentajeZonaAlta: igacPredio.porcentajeZonaAlta,
      porcentajeAgua: igacPredio.porcentajeAgua,
      poligono: igacPredio.poligono,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      activo: true,
    );
    // Dispatch to PredioBloc to create the predio locally
    context.read<PredioBloc>().add(CreatePredioRequested(predio: newPredio));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Predio adoptado: ${igacPredio.nombre}')),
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
                  onTap: (tapPosition, latlng) {
                    if (_polygonClosed) {
                      _onTapLatLng(latlng);
                    } else {
                      final igacPredio = _findPredioAtPoint(latlng, state.prediosIgac);
                      if (igacPredio != null) {
                        _showIgacPredioInfo(igacPredio);
                      } else {
                        _onTapLatLng(latlng);
                      }
                    }
                  },
                  onPositionChanged: (position, hasGesture) {
                    if (hasGesture && igacBaseCatastralEnabled) {
                      final bounds = _mapController.camera.visibleBounds;
                      if (bounds != null) {
                        final bbox = "${bounds.west},${bounds.south},${bounds.east},${bounds.north}";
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
                  // Nota: La capa WMTS del IGAC puede requerir proxy CORS en producción
                  // if (igacBaseCatastralEnabled)
                  //   TileLayer(
                  //       urlTemplate:
                  //           'https://mapas.igac.gov.co/server/rest/services/Catastro/Base_Catastral_Nacional/MapServer/tile/{z}/{y}/{x}',
                  //       userAgentPackageName: 'com.siscat.app',
                  //       maxZoom: 16),
                  
                  // Capa de Polígonos Oficiales IGAC
                  if (igacBaseCatastralEnabled)
                    PolygonLayer(
                      polygons: state.prediosIgac.map((p) {
                        return Polygon(
                          points: _getPointsFromPoligono(p.poligono),
                          color: AppColors.warning.withAlpha(80),
                          borderColor: AppColors.warning,
                          borderStrokeWidth: 1.5,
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
