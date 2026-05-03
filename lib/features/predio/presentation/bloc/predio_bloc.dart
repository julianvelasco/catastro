import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/predio.dart';
import '../../domain/usecases/create_predio_usecase.dart';
import '../../domain/usecases/delete_predio_usecase.dart';
import '../../domain/usecases/get_predios_usecase.dart';
import '../../domain/usecases/update_predio_usecase.dart';

part 'predio_event.dart';
part 'predio_state.dart';

class PredioBloc extends Bloc<PredioEvent, PredioState> {
  final GetPrediosUseCase getPrediosUseCase;
  final CreatePredioUseCase createPredioUseCase;
  final UpdatePredioUseCase updatePredioUseCase;
  final DeletePredioUseCase deletePredioUseCase;

  PredioBloc({
    required this.getPrediosUseCase,
    required this.createPredioUseCase,
    required this.updatePredioUseCase,
    required this.deletePredioUseCase,
  }) : super(const PredioInitial()) {
    on<GetPrediosRequested>(_onGetPrediosRequested);
    on<CreatePredioRequested>(_onCreatePredioRequested);
    on<UpdatePredioRequested>(_onUpdatePredioRequested);
    on<DeletePredioRequested>(_onDeletePredioRequested);
    on<ClearPredioMessage>(_onClearMessage);
  }

  Future<void> _onGetPrediosRequested(
    GetPrediosRequested event,
    Emitter<PredioState> emit,
  ) async {
    emit(const PredioLoading());

    final result = await getPrediosUseCase(
      GetPrediosParams(userId: event.userId),
    );

    result.fold(
      (failure) => emit(PredioError(message: failure.message)),
      (predios) => emit(PrediosLoaded(predios: predios)),
    );
  }

  Future<void> _onCreatePredioRequested(
    CreatePredioRequested event,
    Emitter<PredioState> emit,
  ) async {
    emit(const PredioLoading());

    final result = await createPredioUseCase(
      CreatePredioParams(predio: event.predio),
    );

    result.fold(
      (failure) => emit(PredioError(message: failure.message)),
      (predioId) => emit(PredioCreated(predioId: predioId)),
    );
  }

  Future<void> _onUpdatePredioRequested(
    UpdatePredioRequested event,
    Emitter<PredioState> emit,
  ) async {
    emit(const PredioLoading());

    final result = await updatePredioUseCase(
      UpdatePredioParams(predio: event.predio),
    );

    result.fold(
      (failure) => emit(PredioError(message: failure.message)),
      (_) => emit(PredioUpdated(predio: event.predio)),
    );
  }

  Future<void> _onDeletePredioRequested(
    DeletePredioRequested event,
    Emitter<PredioState> emit,
  ) async {
    emit(const PredioLoading());

    final result = await deletePredioUseCase(
      DeletePredioParams(predioId: event.predioId),
    );

    result.fold(
      (failure) => emit(PredioError(message: failure.message)),
      (_) => emit(PredioDeleted(predioId: event.predioId)),
    );
  }

  Future<void> _onClearMessage(
    ClearPredioMessage event,
    Emitter<PredioState> emit,
  ) async {
    emit(const PredioInitial());
  }
}
