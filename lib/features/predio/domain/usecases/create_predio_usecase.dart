import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/predio.dart';
import '../repositories/predio_repository.dart';

class CreatePredioUseCase implements UseCaseWithEither<String, CreatePredioParams> {
  final PredioRepository repository;

  CreatePredioUseCase(this.repository);

  @override
  Future<Either<Failure, String>> call(CreatePredioParams params) async {
    return await repository.createPredio(params.predio);
  }
}

class CreatePredioParams extends Equatable {
  final Predio predio;

  const CreatePredioParams({required this.predio});

  @override
  List<Object?> get props => [predio];
}
