import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/predio.dart';
import '../repositories/predio_repository.dart';

class GetPrediosIgacUseCase {
  final PredioRepository repository;

  GetPrediosIgacUseCase(this.repository);

  Future<Either<Failure, List<Predio>>> call(String bbox) async {
    return await repository.getPrediosPublicos(bbox);
  }
}
