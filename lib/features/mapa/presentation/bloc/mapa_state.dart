import 'package:equatable/equatable.dart';
import '../../domain/entities/preferencias_mapa.dart';
import '../../../predio/domain/entities/predio.dart';

enum MapaStatus { initial, loading, success, failure }

class MapaState extends Equatable {
  final MapaStatus status;
  final List<Predio> predios;
  final List<Predio> prediosFiltrados;
  final Predio? predioSeleccionado;
  final PreferenciasMapa preferencias;
  final String? errorMessage;

  const MapaState({
    this.status = MapaStatus.initial,
    this.predios = const [],
    this.prediosFiltrados = const [],
    this.predioSeleccionado,
    required this.preferencias,
    this.errorMessage,
  });

  MapaState copyWith({
    MapaStatus? status,
    List<Predio>? predios,
    List<Predio>? prediosFiltrados,
    Predio? predioSeleccionado,
    PreferenciasMapa? preferencias,
    String? errorMessage,
  }) {
    return MapaState(
      status: status ?? this.status,
      predios: predios ?? this.predios,
      prediosFiltrados: prediosFiltrados ?? this.prediosFiltrados,
      predioSeleccionado: predioSeleccionado, // Permite null
      preferencias: preferencias ?? this.preferencias,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        predios,
        prediosFiltrados,
        predioSeleccionado,
        preferencias,
        errorMessage,
      ];
}
