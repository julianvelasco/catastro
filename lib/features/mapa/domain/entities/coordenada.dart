import 'package:equatable/equatable.dart';

class Coordenada extends Equatable {
  final double latitud;
  final double longitud;

  const Coordenada({
    required this.latitud,
    required this.longitud,
  });

  Coordenada copyWith({double? latitud, double? longitud}) {
    return Coordenada(
      latitud: latitud ?? this.latitud,
      longitud: longitud ?? this.longitud,
    );
  }

  @override
  List<Object?> get props => [latitud, longitud];
}
