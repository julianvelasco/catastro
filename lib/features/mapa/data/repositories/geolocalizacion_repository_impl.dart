import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/coordenada.dart';
import '../../domain/repositories/geolocalizacion_repository.dart';
import '../datasources/geolocalizacion_ds.dart';

class GeolocalizacionRepositoryImpl implements GeolocalizacionRepository {
  final GeolocalizacionDataSource dataSource;

  GeolocalizacionRepositoryImpl({required this.dataSource});

  @override
  Future<Either<Failure, Coordenada>> getUbicacionActual() async {
    try {
      final ubicacion = await dataSource.getUbicacionActual();
      return Right(ubicacion);
    } catch (e) {
      return Left(LocationFailure(e.toString()));
    }
  }

  @override
  Stream<Coordenada> watchUbicacionActual() {
    return dataSource.watchUbicacionActual();
  }

  @override
  Future<Either<Failure, bool>> checkPermissions() async {
    try {
      final hasPermission = await dataSource.checkPermissions();
      return Right(hasPermission);
    } catch (e) {
      return Left(LocationFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> requestPermissions() async {
    try {
      final hasPermission = await dataSource.requestPermissions();
      return Right(hasPermission);
    } catch (e) {
      return Left(LocationFailure(e.toString()));
    }
  }
}
