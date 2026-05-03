import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/coordenada.dart';
import '../repositories/geolocalizacion_repository.dart';

class ObtenerUbicacionUseCase implements UseCaseWithEither<Coordenada, NoParams> {
  final GeolocalizacionRepository repository;

  ObtenerUbicacionUseCase(this.repository);

  @override
  Future<Either<Failure, Coordenada>> call(NoParams params) async {
    return await repository.getUbicacionActual();
  }

  Stream<Coordenada> watchUbicacion() {
    return repository.watchUbicacionActual();
  }
}
