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

  PreferenciasMapa copyWith({double? zoom, Coordenada? centro, String? capaBase}) {
    return PreferenciasMapa(
      zoom: zoom ?? this.zoom,
      centro: centro ?? this.centro,
      capaBase: capaBase ?? this.capaBase,
    );
  }

  @override
  List<Object?> get props => [zoom, centro, capaBase];
}
