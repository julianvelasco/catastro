import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../predio/domain/entities/predio.dart';
import '../entities/filtro_zona.dart';

abstract class MapaRepository {
  Future<Either<Failure, List<Predio>>> getPredios();
  Future<Either<Failure, List<Predio>>> filtrarPredios(FiltroZona filtro);
  Future<Either<Failure, List<Predio>>> buscarPredio(String query);
}
