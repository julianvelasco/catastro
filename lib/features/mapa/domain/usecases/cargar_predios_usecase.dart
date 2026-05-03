import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../predio/domain/entities/predio.dart';
import '../repositories/mapa_repository.dart';

class CargarPrediosUseCase implements UseCaseWithEither<List<Predio>, NoParams> {
  final MapaRepository repository;

  CargarPrediosUseCase(this.repository);

  @override
  Future<Either<Failure, List<Predio>>> call(NoParams params) async {
    return await repository.getPredios();
  }
}
