import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/preferencias_mapa.dart';
import '../../domain/entities/coordenada.dart';

abstract class MapaLocalDataSource {
  Future<PreferenciasMapa?> getPreferencias();
  Future<void> savePreferencias(PreferenciasMapa preferencias);
}

class MapaLocalDataSourceImpl implements MapaLocalDataSource {
  final SharedPreferences sharedPreferences;
  static const String _prefKey = 'mapa_preferencias';

  MapaLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<PreferenciasMapa?> getPreferencias() async {
    final jsonString = sharedPreferences.getString(_prefKey);
    if (jsonString != null) {
      final Map<String, dynamic> jsonMap = json.decode(jsonString);
      return PreferenciasMapa(
        zoom: jsonMap['zoom'] ?? 12.0,
        centro: Coordenada(
          latitud: jsonMap['latitud'] ?? 4.570868,
          longitud: jsonMap['longitud'] ?? -74.297333,
        ),
        capaBase: jsonMap['capaBase'] ?? 'osm',
      );
    }
    return null;
  }

  @override
  Future<void> savePreferencias(PreferenciasMapa preferencias) async {
    final Map<String, dynamic> jsonMap = {
      'zoom': preferencias.zoom,
      'latitud': preferencias.centro.latitud,
      'longitud': preferencias.centro.longitud,
      'capaBase': preferencias.capaBase,
    };
    await sharedPreferences.setString(_prefKey, json.encode(jsonMap));
  }
}
