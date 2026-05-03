import 'package:equatable/equatable.dart';

class Coordenada extends Equatable {
  final double latitud;
  final double longitud;

  const Coordenada({
    required this.latitud,
    required this.longitud,
  });

  @override
  List<Object?> get props => [latitud, longitud];
}
