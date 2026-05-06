import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/predio.dart';

abstract class PredioRepository {
  Future<Either<Failure, List<Predio>>> getPrediosByUserId(String userId);
  Future<Either<Failure, Predio>> getPredioById(String predioId);
  Future<Either<Failure, String>> createPredio(Predio predio);
  Future<Either<Failure, void>> updatePredio(Predio predio);
  Future<Either<Failure, void>> deletePredio(String predioId);
  Future<Either<Failure, Predio>> getPredioByMatricula(String matricula);
  Future<Either<Failure, List<Predio>>> getPrediosPublicos(String bbox);
}
