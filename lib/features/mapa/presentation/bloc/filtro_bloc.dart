import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/filtro_zona.dart';
import 'filtro_event.dart';
import 'filtro_state.dart';

class FiltroBloc extends Bloc<FiltroEvent, FiltroState> {
  FiltroBloc() : super(const FiltroState()) {
    on<CambiarMunicipio>(_onCambiarMunicipio);
    on<CambiarVereda>(_onCambiarVereda);
    on<LimpiarFiltros>(_onLimpiarFiltros);
  }

  void _onCambiarMunicipio(CambiarMunicipio event, Emitter<FiltroState> emit) {
    emit(state.copyWith(
      filtro: FiltroZona(
        municipioId: event.municipioId,
        vereda: state.filtro.vereda,
      ),
    ));
  }

  void _onCambiarVereda(CambiarVereda event, Emitter<FiltroState> emit) {
    emit(state.copyWith(
      filtro: FiltroZona(
        municipioId: state.filtro.municipioId,
        vereda: event.vereda,
      ),
    ));
  }

  void _onLimpiarFiltros(LimpiarFiltros event, Emitter<FiltroState> emit) {
    emit(const FiltroState());
  }
}
