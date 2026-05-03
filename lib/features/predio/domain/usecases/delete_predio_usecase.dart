import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/predio_repository.dart';

class DeletePredioUseCase implements UseCaseWithEither<void, DeletePredioParams> {
  final PredioRepository repository;

  DeletePredioUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(DeletePredioParams params) async {
    return await repository.deletePredio(params.predioId);
  }
}

class DeletePredioParams extends Equatable {
  final String predioId;

  const DeletePredioParams({required this.predioId});

  @override
  List<Object?> get props => [predioId];
}
