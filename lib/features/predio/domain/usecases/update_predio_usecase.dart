import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/predio.dart';
import '../repositories/predio_repository.dart';

class UpdatePredioUseCase implements UseCaseWithEither<void, UpdatePredioParams> {
  final PredioRepository repository;

  UpdatePredioUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(UpdatePredioParams params) async {
    return await repository.updatePredio(params.predio);
  }
}

class UpdatePredioParams extends Equatable {
  final Predio predio;

  const UpdatePredioParams({required this.predio});

  @override
  List<Object?> get props => [predio];
}
