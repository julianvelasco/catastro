import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/preferencias_mapa.dart';
import '../../domain/usecases/cargar_predios_usecase.dart';
import '../../domain/usecases/filtrar_predios_usecase.dart';
import '../../domain/usecases/buscar_predio_usecase.dart';
import '../../domain/usecases/obtener_preferencias_usecase.dart';
import '../../domain/usecases/guardar_preferencias_usecase.dart';
import '../../../predio/domain/usecases/get_predios_igac_usecase.dart';
import 'mapa_event.dart';
import 'mapa_state.dart';

class MapaBloc extends Bloc<MapaEvent, MapaState> {
  final CargarPrediosUseCase cargarPrediosUseCase;
  final FiltrarPrediosUseCase filtrarPrediosUseCase;
  final BuscarPredioUseCase buscarPredioUseCase;
  final ObtenerPreferenciasUseCase obtenerPreferenciasUseCase;
  final GuardarPreferenciasUseCase guardarPreferenciasUseCase;
  final GetPrediosIgacUseCase getPrediosIgacUseCase;

  MapaBloc({
    required this.cargarPrediosUseCase,
    required this.filtrarPrediosUseCase,
    required this.buscarPredioUseCase,
    required this.obtenerPreferenciasUseCase,
    required this.guardarPreferenciasUseCase,
    required this.getPrediosIgacUseCase,
  }) : super(MapaState(preferencias: PreferenciasMapa.defaultPreferences())) {
    on<InicializarMapa>(_onInicializarMapa);
    on<CargarPredios>(_onCargarPredios);
    on<FiltrarPrediosEvent>(_onFiltrarPredios);
    on<BuscarPredioEvent>(_onBuscarPredio);
    on<ActualizarPreferencias>(_onActualizarPreferencias);
    on<SeleccionarPredio>(_onSeleccionarPredio);
    on<CargarPrediosIgac>(_onCargarPrediosIgac);
  }

  Future<void> _onInicializarMapa(InicializarMapa event, Emitter<MapaState> emit) async {
    emit(state.copyWith(status: MapaStatus.loading));
    final prefsResult = await obtenerPreferenciasUseCase(NoParams());
    
    await prefsResult.fold(
      (failure) async {
        emit(state.copyWith(
          status: MapaStatus.failure,
          errorMessage: 'Error al cargar preferencias',
        ));
      },
      (prefs) async {
        emit(state.copyWith(preferencias: prefs));
        add(CargarPredios());
      },
    );
  }

  Future<void> _onCargarPredios(CargarPredios event, Emitter<MapaState> emit) async {
    emit(state.copyWith(status: MapaStatus.loading));
    final result = await cargarPrediosUseCase(NoParams());
    
    result.fold(
      (failure) => emit(state.copyWith(
        status: MapaStatus.failure,
        errorMessage: 'Error al cargar predios',
      )),
      (predios) => emit(state.copyWith(
        status: MapaStatus.success,
        predios: predios,
        prediosFiltrados: predios,
      )),
    );
  }

  Future<void> _onFiltrarPredios(FiltrarPrediosEvent event, Emitter<MapaState> emit) async {
    emit(state.copyWith(status: MapaStatus.loading));
    final result = await filtrarPrediosUseCase(event.filtro);
    
    result.fold(
      (failure) => emit(state.copyWith(
        status: MapaStatus.failure,
        errorMessage: 'Error al filtrar predios',
      )),
      (predios) => emit(state.copyWith(
        status: MapaStatus.success,
        prediosFiltrados: predios,
      )),
    );
  }

  Future<void> _onBuscarPredio(BuscarPredioEvent event, Emitter<MapaState> emit) async {
    emit(state.copyWith(status: MapaStatus.loading));
    final result = await buscarPredioUseCase(event.query);
    
    result.fold(
      (failure) => emit(state.copyWith(
        status: MapaStatus.failure,
        errorMessage: 'Error al buscar predio',
      )),
      (predios) => emit(state.copyWith(
        status: MapaStatus.success,
        prediosFiltrados: predios,
      )),
    );
  }

  Future<void> _onActualizarPreferencias(ActualizarPreferencias event, Emitter<MapaState> emit) async {
    emit(state.copyWith(preferencias: event.preferencias));
    await guardarPreferenciasUseCase(event.preferencias);
  }

  void _onSeleccionarPredio(SeleccionarPredio event, Emitter<MapaState> emit) {
    emit(state.copyWith(predioSeleccionado: event.predio));
  }

  Future<void> _onCargarPrediosIgac(CargarPrediosIgac event, Emitter<MapaState> emit) async {
    emit(state.copyWith(status: MapaStatus.loading));
    final result = await getPrediosIgacUseCase(event.bbox);

    result.fold(
      (failure) => emit(state.copyWith(
        status: MapaStatus.failure,
        errorMessage: 'Error al cargar predios del IGAC',
      )),
      (predios) => emit(state.copyWith(
        status: MapaStatus.success,
        prediosIgac: predios,
      )),
    );
  }
}
