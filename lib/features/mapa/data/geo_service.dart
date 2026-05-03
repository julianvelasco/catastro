import 'package:latlong2/latlong.dart';

class GeoService {
  Future<Map<String, int>> classifyPolygon(
      List<LatLng> polygon, String municipioId) async {
    // Simulación de llamada a endpoint /api/v1/geo/classify
    await Future.delayed(const Duration(seconds: 1));
    // Valores de muestra consistentes para demo
    return {
      'bosque': 38,
      'agricola': 52,
      'zona_alta': 10,
      'agua': 0,
    };
  }
}
