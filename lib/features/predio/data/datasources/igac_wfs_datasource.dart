import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/predio_model.dart';

abstract class IgacWfsDatasource {
  /// Obtiene predios desde el servicio WFS del IGAC filtrados por un área (BBOX)
  Future<List<PredioModel>> getPrediosInBbox(String bbox);
}

class IgacWfsDatasourceImpl implements IgacWfsDatasource {
  final Dio dio;
  final SharedPreferences sharedPreferences;

  static const String baseUrl =
      'https://dservices2.arcgis.com/RVvWzU3lgJISqdke/arcgis/services/CATASTRO_PUBLICO_28022026/WFSServer';
  
  static const String cacheKeyPrefix = 'WFS_CACHE_';

  IgacWfsDatasourceImpl({
    required this.dio,
    required this.sharedPreferences,
  });

  @override
  Future<List<PredioModel>> getPrediosInBbox(String bbox) async {
    // 1. Verificar Cache
    final cachedData = sharedPreferences.getString('$cacheKeyPrefix$bbox');
    if (cachedData != null) {
      final List<dynamic> jsonList = json.decode(cachedData);
      return jsonList.map((e) => PredioModel.fromJson(e)).toList();
    }

    try {
      // 2. Query WFS (GetFeature)
      final response = await dio.get(
        baseUrl,
        queryParameters: {
          'service': 'WFS',
          'version': '2.0.0',
          'request': 'GetFeature',
          'typeNames': 'CATASTRO_PUBLICO_28022026:U_TERRENO', // O R_TERRENO según sea el caso
          'outputFormat': 'GEOJSON',
          'srsName': 'EPSG:4326',
          'bbox': bbox,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final features = data['features'] as List<dynamic>;

        final predios = features.map((feature) {
          final props = feature['properties'] as Map<String, dynamic>;
          final geometry = feature['geometry'] as Map<String, dynamic>;

          // Mapeo de GeoJSON IGAC a PredioModel
          return _mapIgacToPredioModel(props, geometry);
        }).toList();

        // 3. Guardar en Cache
        final jsonToCache = json.encode(predios.map((e) => e.toJson()).toList());
        await sharedPreferences.setString('$cacheKeyPrefix$bbox', jsonToCache);

        return predios;
      } else {
        throw Exception('Error al conectar con el WFS del IGAC');
      }
    } catch (e) {
      rethrow;
    }
  }

  PredioModel _mapIgacToPredioModel(Map<String, dynamic> props, Map<String, dynamic> geometry) {
    // Nota: Los nombres de los campos de propiedades dependen del esquema exacto del WFS
    // Aquí usamos una aproximación basada en estándares del IGAC
    return PredioModel(
      id: props['OBJECTID']?.toString() ?? props['CODIGO_PREDIAL'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      userId: 'system', // Usuario por defecto para datos públicos
      nombre: props['NOMBRE_PREDIO'] ?? 'Predio Sin Nombre',
      matricula: props['MATRICULA_INMOBILIARIA'] ?? 'N/A',
      codigoPredial: props['CODIGO_PREDIAL'] ?? 'N/A',
      municipioId: props['MUNICIPIO'] ?? '',
      municipioNombre: props['NOM_MUNICIPIO'] ?? '',
      vereda: props['VEREDA'] ?? '',
      direccion: props['DIRECCION'] ?? 'N/A',
      areaHectareas: (props['AREA_TERRENO'] as num?)?.toDouble() ?? 0.0,
      areaCatastralHectareas: (props['AREA_CATASTRAL'] as num?)?.toDouble() ?? 0.0,
      avaluoCatastral: (props['AVALUO'] as num?)?.toDouble() ?? 0.0,
      usoDeSuelo: props['DESTINO_ECONOMICO'] ?? 'Sin Clasificar',
      areaConstruida: (props['AREA_CONSTRUIDA'] as num?)?.toDouble() ?? 0.0,
      tieneConstrucciones: (props['AREA_CONSTRUIDA'] as num? ?? 0) > 0,
      porcentajeBosque: 0,
      porcentajeAgricola: 0,
      porcentajeZonaAlta: 0,
      porcentajeAgua: 0,
      poligono: geometry,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      activo: true,
    );
  }
}
