import 'package:equatable/equatable.dart';
import '../../domain/entities/coordenada.dart';

abstract class GeolocalizacionEvent extends Equatable {
  const GeolocalizacionEvent();

  @override
  List<Object?> get props => [];
}

class VerificarPermisos extends GeolocalizacionEvent {}

class SolicitarPermisos extends GeolocalizacionEvent {}

class ObtenerUbicacionActual extends GeolocalizacionEvent {}

class IniciarSeguimientoUbicacion extends GeolocalizacionEvent {}

class DetenerSeguimientoUbicacion extends GeolocalizacionEvent {}

class UbicacionCambiada extends GeolocalizacionEvent {
  final Coordenada ubicacion;
  const UbicacionCambiada(this.ubicacion);

  @override
  List<Object?> get props => [ubicacion];
}
