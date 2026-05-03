part of 'predio_bloc.dart';

abstract class PredioEvent extends Equatable {
  const PredioEvent();

  @override
  List<Object?> get props => [];
}

class GetPrediosRequested extends PredioEvent {
  final String userId;

  const GetPrediosRequested({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class CreatePredioRequested extends PredioEvent {
  final Predio predio;

  const CreatePredioRequested({required this.predio});

  @override
  List<Object?> get props => [predio];
}

class UpdatePredioRequested extends PredioEvent {
  final Predio predio;

  const UpdatePredioRequested({required this.predio});

  @override
  List<Object?> get props => [predio];
}

class DeletePredioRequested extends PredioEvent {
  final String predioId;

  const DeletePredioRequested({required this.predioId});

  @override
  List<Object?> get props => [predioId];
}

class ClearPredioMessage extends PredioEvent {
  const ClearPredioMessage();
}
