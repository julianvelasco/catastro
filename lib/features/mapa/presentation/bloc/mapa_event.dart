import 'package:equatable/equatable.dart';
import '../../domain/entities/filtro_zona.dart';
import '../../domain/entities/preferencias_mapa.dart';
import '../../../predio/domain/entities/predio.dart';

abstract class MapaEvent extends Equatable {
  const MapaEvent();

  @override
  List<Object?> get props => [];
}

class InicializarMapa extends MapaEvent {}

class CargarPredios extends MapaEvent {}

class FiltrarPrediosEvent extends MapaEvent {
  final FiltroZona filtro;
  const FiltrarPrediosEvent(this.filtro);

  @override
  List<Object?> get props => [filtro];
}

class BuscarPredioEvent extends MapaEvent {
  final String query;
  const BuscarPredioEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class ActualizarPreferencias extends MapaEvent {
  final PreferenciasMapa preferencias;
  const ActualizarPreferencias(this.preferencias);

  @override
  List<Object?> get props => [preferencias];
}

class SeleccionarPredio extends MapaEvent {
  final Predio? predio;
  const SeleccionarPredio(this.predio);

  @override
  List<Object?> get props => [predio];
}

class CargarPrediosIgac extends MapaEvent {
  final String bbox;
  const CargarPrediosIgac(this.bbox);

  @override
  List<Object?> get props => [bbox];
}
