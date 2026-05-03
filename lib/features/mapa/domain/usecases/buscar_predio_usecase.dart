import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../predio/domain/entities/predio.dart';
import '../repositories/mapa_repository.dart';

class BuscarPredioUseCase implements UseCaseWithEither<List<Predio>, String> {
  final MapaRepository repository;

  BuscarPredioUseCase(this.repository);

  @override
  Future<Either<Failure, List<Predio>>> call(String params) async {
    return await repository.buscarPredio(params);
  }
}
