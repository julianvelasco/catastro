import 'package:equatable/equatable.dart';
import '../../domain/entities/coordenada.dart';

enum GeolocalizacionStatus { initial, loading, success, failure, denied }

class GeolocalizacionState extends Equatable {
  final GeolocalizacionStatus status;
  final Coordenada? ubicacion;
  final bool tienePermisos;
  final String? errorMessage;

  const GeolocalizacionState({
    this.status = GeolocalizacionStatus.initial,
    this.ubicacion,
    this.tienePermisos = false,
    this.errorMessage,
  });

  GeolocalizacionState copyWith({
    GeolocalizacionStatus? status,
    Coordenada? ubicacion,
    bool? tienePermisos,
    String? errorMessage,
  }) {
    return GeolocalizacionState(
      status: status ?? this.status,
      ubicacion: ubicacion ?? this.ubicacion,
      tienePermisos: tienePermisos ?? this.tienePermisos,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, ubicacion, tienePermisos, errorMessage];
}
