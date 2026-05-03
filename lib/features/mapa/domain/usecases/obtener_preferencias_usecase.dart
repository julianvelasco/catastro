import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/preferencias_mapa.dart';
import '../repositories/preferencias_repository.dart';

class ObtenerPreferenciasUseCase implements UseCaseWithEither<PreferenciasMapa, NoParams> {
  final PreferenciasRepository repository;

  ObtenerPreferenciasUseCase(this.repository);

  @override
  Future<Either<Failure, PreferenciasMapa>> call(NoParams params) async {
    return await repository.getPreferencias();
  }
}
