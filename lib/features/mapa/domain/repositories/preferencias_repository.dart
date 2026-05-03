import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/preferencias_mapa.dart';

abstract class PreferenciasRepository {
  Future<Either<Failure, PreferenciasMapa>> getPreferencias();
  Future<Either<Failure, void>> savePreferencias(PreferenciasMapa preferencias);
}
