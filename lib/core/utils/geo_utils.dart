import 'dart:math';
import 'package:latlong2/latlong.dart';

/// Utilidades geoespaciales para cálculo de áreas y conversión de coordenadas
class GeoUtils {
  /// Calcula el área de un polígono en hectáreas usando el algoritmo Shoelace
  /// con proyección a coordenadas métricas (aproximación UTM)
  static double calcularAreaHectareas(List<LatLng> vertices) {
    if (vertices.length < 3) return 0.0;

    // Convertir lat/lng a metros (proyección simple desde el centroide)
    final centroid = _calcularCentroide(vertices);
    final cosLat = cos(centroid.latitudeInRad);

    final List<Point<double>> puntos = vertices.map((v) {
      // Grados a metros (aproximación)
      final x = (v.longitude - centroid.longitude) * cosLat * 111319.9;
      final y = (v.latitude - centroid.latitude) * 111319.9;
      return Point(x, y);
    }).toList();

    // Algoritmo Shoelace para área en metros cuadrados
    double area = 0.0;
    for (int i = 0; i < puntos.length; i++) {
      final j = (i + 1) % puntos.length;
      area += puntos[i].x * puntos[j].y;
      area -= puntos[j].x * puntos[i].y;
    }
    area = area.abs() / 2.0;

    // Convertir m² a hectáreas
    return area / 10000.0;
  }

  /// Calcula el centroide de un polígono
  static LatLng _calcularCentroide(List<LatLng> vertices) {
    double sumLat = 0, sumLng = 0;
    for (final v in vertices) {
      sumLat += v.latitude;
      sumLng += v.longitude;
    }
    return LatLng(sumLat / vertices.length, sumLng / vertices.length);
  }

  /// Formatea un área para mostrar en la interfaz
  /// Usa hectáreas si >= 0.01 ha, metros cuadrados si menor
  static String formatearArea(double hectareas) {
    if (hectareas >= 0.01) {
      return '${hectareas.toStringAsFixed(2)} ha';
    } else {
      final m2 = hectareas * 10000;
      return '${m2.toStringAsFixed(1)} m²';
    }
  }

  /// Calcula la distancia entre dos puntos en metros
  static double distanciaMetros(LatLng a, LatLng b) {
    const distance = Distance();
    return distance.as(LengthUnit.Meter, a, b);
  }

  /// Verifica si un punto está dentro de un polígono
  static bool puntoEnPoligono(LatLng punto, List<LatLng> poligono) {
    int intersections = 0;
    for (int i = 0; i < poligono.length; i++) {
      final j = (i + 1) % poligono.length;
      final xi = poligono[i].latitude, yi = poligono[i].longitude;
      final xj = poligono[j].latitude, yj = poligono[j].longitude;
      final px = punto.latitude, py = punto.longitude;

      if (((yi > py) != (yj > py)) &&
          (px < (xj - xi) * (py - yi) / (yj - yi) + xi)) {
        intersections++;
      }
    }
    return intersections % 2 == 1;
  }

  /// Convierte un polígono a formato GeoJSON
  static Map<String, dynamic> toGeoJson(List<LatLng> vertices) {
    final coordinates = vertices
        .map((v) => [v.longitude, v.latitude])
        .toList();
    // Cerrar el polígono
    if (coordinates.isNotEmpty) {
      coordinates.add(coordinates.first);
    }

    return {
      'type': 'Feature',
      'geometry': {
        'type': 'Polygon',
        'coordinates': [coordinates],
      },
      'properties': {},
    };
  }
}
