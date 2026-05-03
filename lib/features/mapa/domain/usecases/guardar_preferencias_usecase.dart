import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/preferencias_mapa.dart';
import '../repositories/preferencias_repository.dart';

class GuardarPreferenciasUseCase implements UseCase<void, PreferenciasMapa> {
  final PreferenciasRepository repository;

  GuardarPreferenciasUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(PreferenciasMapa params) async {
    return await repository.savePreferencias(params);
  }
}
