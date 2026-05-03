import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../predio/domain/entities/predio.dart';
import '../entities/filtro_zona.dart';
import '../repositories/mapa_repository.dart';

class FiltrarPrediosUseCase implements UseCaseWithEither<List<Predio>, FiltroZona> {
  final MapaRepository repository;

  FiltrarPrediosUseCase(this.repository);

  @override
  Future<Either<Failure, List<Predio>>> call(FiltroZona params) async {
    return await repository.filtrarPredios(params);
  }
}
