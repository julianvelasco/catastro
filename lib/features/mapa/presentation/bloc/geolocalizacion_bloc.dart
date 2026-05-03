import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/repositories/geolocalizacion_repository.dart';
import '../../domain/usecases/obtener_ubicacion_usecase.dart';
import 'geolocalizacion_event.dart';
import 'geolocalizacion_state.dart';

class GeolocalizacionBloc extends Bloc<GeolocalizacionEvent, GeolocalizacionState> {
  final ObtenerUbicacionUseCase obtenerUbicacionUseCase;
  final GeolocalizacionRepository repository;
  StreamSubscription? _ubicacionSubscription;

  GeolocalizacionBloc({
    required this.obtenerUbicacionUseCase,
    required this.repository,
  }) : super(const GeolocalizacionState()) {
    on<VerificarPermisos>(_onVerificarPermisos);
    on<SolicitarPermisos>(_onSolicitarPermisos);
    on<ObtenerUbicacionActual>(_onObtenerUbicacionActual);
    on<IniciarSeguimientoUbicacion>(_onIniciarSeguimientoUbicacion);
    on<DetenerSeguimientoUbicacion>(_onDetenerSeguimientoUbicacion);
    on<UbicacionCambiada>(_onUbicacionCambiada);
  }

  Future<void> _onVerificarPermisos(VerificarPermisos event, Emitter<GeolocalizacionState> emit) async {
    final result = await repository.checkPermissions();
    result.fold(
      (failure) => emit(state.copyWith(status: GeolocalizacionStatus.failure)),
      (hasPermission) => emit(state.copyWith(tienePermisos: hasPermission)),
    );
  }

  Future<void> _onSolicitarPermisos(SolicitarPermisos event, Emitter<GeolocalizacionState> emit) async {
    final result = await repository.requestPermissions();
    result.fold(
      (failure) => emit(state.copyWith(status: GeolocalizacionStatus.failure)),
      (hasPermission) {
        emit(state.copyWith(tienePermisos: hasPermission));
        if (hasPermission) {
          add(ObtenerUbicacionActual());
        } else {
          emit(state.copyWith(status: GeolocalizacionStatus.denied));
        }
      },
    );
  }

  Future<void> _onObtenerUbicacionActual(ObtenerUbicacionActual event, Emitter<GeolocalizacionState> emit) async {
    emit(state.copyWith(status: GeolocalizacionStatus.loading));
    final result = await obtenerUbicacionUseCase(NoParams());
    
    result.fold(
      (failure) => emit(state.copyWith(
        status: GeolocalizacionStatus.failure,
        errorMessage: 'Error al obtener ubicación',
      )),
      (ubicacion) => emit(state.copyWith(
        status: GeolocalizacionStatus.success,
        ubicacion: ubicacion,
      )),
    );
  }

  void _onIniciarSeguimientoUbicacion(IniciarSeguimientoUbicacion event, Emitter<GeolocalizacionState> emit) {
    _ubicacionSubscription?.cancel();
    _ubicacionSubscription = obtenerUbicacionUseCase.watchUbicacion().listen(
      (ubicacion) => add(UbicacionCambiada(ubicacion)),
    );
  }

  void _onDetenerSeguimientoUbicacion(DetenerSeguimientoUbicacion event, Emitter<GeolocalizacionState> emit) {
    _ubicacionSubscription?.cancel();
  }

  void _onUbicacionCambiada(UbicacionCambiada event, Emitter<GeolocalizacionState> emit) {
    emit(state.copyWith(
      status: GeolocalizacionStatus.success,
      ubicacion: event.ubicacion,
    ));
  }

  @override
  Future<void> close() {
    _ubicacionSubscription?.cancel();
    return super.close();
  }
}
