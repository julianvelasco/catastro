import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/coordenada.dart';

abstract class GeolocalizacionRepository {
  Future<Either<Failure, Coordenada>> getUbicacionActual();
  Stream<Coordenada> watchUbicacionActual();
  Future<Either<Failure, bool>> checkPermissions();
  Future<Either<Failure, bool>> requestPermissions();
}
