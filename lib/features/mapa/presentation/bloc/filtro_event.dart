import 'package:equatable/equatable.dart';
import '../../domain/entities/filtro_zona.dart';

abstract class FiltroEvent extends Equatable {
  const FiltroEvent();

  @override
  List<Object?> get props => [];
}

class CambiarMunicipio extends FiltroEvent {
  final String? municipioId;
  const CambiarMunicipio(this.municipioId);

  @override
  List<Object?> get props => [municipioId];
}

class CambiarVereda extends FiltroEvent {
  final String? vereda;
  const CambiarVereda(this.vereda);

  @override
  List<Object?> get props => [vereda];
}

class LimpiarFiltros extends FiltroEvent {}
