import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/predio.dart';
import '../repositories/predio_repository.dart';

class GetPrediosUseCase implements UseCaseWithEither<List<Predio>, GetPrediosParams> {
  final PredioRepository repository;

  GetPrediosUseCase(this.repository);

  @override
  Future<Either<Failure, List<Predio>>> call(GetPrediosParams params) async {
    return await repository.getPrediosByUserId(params.userId);
  }
}

class GetPrediosParams extends Equatable {
  final String userId;

  const GetPrediosParams({required this.userId});

  @override
  List<Object?> get props => [userId];
}
