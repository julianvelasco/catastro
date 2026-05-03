import 'package:equatable/equatable.dart';
import 'coordenada.dart';

class PreferenciasMapa extends Equatable {
  final double zoom;
  final Coordenada centro;
  final String capaBase; // 'osm', 'satelite', 'terreno'

  const PreferenciasMapa({
    required this.zoom,
    required this.centro,
    required this.capaBase,
  });

  factory PreferenciasMapa.defaultPreferences() {
    return const PreferenciasMapa(
      zoom: 12.0,
      centro: Coordenada(latitud: 4.570868, longitud: -74.297333), // Colombia default
      capaBase: 'osm',
    );
  }

  @override
  List<Object?> get props => [zoom, centro, capaBase];
}
