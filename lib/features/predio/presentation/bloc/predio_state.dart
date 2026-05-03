part of 'predio_bloc.dart';

abstract class PredioState extends Equatable {
  const PredioState();

  @override
  List<Object?> get props => [];
}

class PredioInitial extends PredioState {
  const PredioInitial();
}

class PredioLoading extends PredioState {
  const PredioLoading();
}

class PrediosLoaded extends PredioState {
  final List<Predio> predios;

  const PrediosLoaded({required this.predios});

  @override
  List<Object?> get props => [predios];
}

class PredioCreated extends PredioState {
  final String predioId;

  const PredioCreated({required this.predioId});

  @override
  List<Object?> get props => [predioId];
}

class PredioUpdated extends PredioState {
  final Predio predio;

  const PredioUpdated({required this.predio});

  @override
  List<Object?> get props => [predio];
}

class PredioDeleted extends PredioState {
  final String predioId;

  const PredioDeleted({required this.predioId});

  @override
  List<Object?> get props => [predioId];
}

class PredioError extends PredioState {
  final String message;

  const PredioError({required this.message});

  @override
  List<Object?> get props => [message];
}
