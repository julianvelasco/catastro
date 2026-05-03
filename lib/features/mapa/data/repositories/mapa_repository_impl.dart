import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../../predio/data/datasources/predio_remote_ds.dart';
import '../../../predio/domain/entities/predio.dart';
import '../../domain/entities/filtro_zona.dart';
import '../../domain/repositories/mapa_repository.dart';

class MapaRepositoryImpl implements MapaRepository {
  final PredioRemoteDataSource remoteDataSource;
  final AuthRepository authRepository;

  MapaRepositoryImpl({
    required this.remoteDataSource,
    required this.authRepository,
  });

  @override
  Future<Either<Failure, List<Predio>>> getPredios() async {
    try {
      final userResult = await authRepository.getCurrentUser();
      return await userResult.fold(
        (failure) async => Left(failure),
        (user) async {
          final predios = await remoteDataSource.getPrediosByUserId(user.id);
          return Right(predios);
        },
      );
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Predio>>> filtrarPredios(
      FiltroZona filtro) async {
    try {
      final prediosResult = await getPredios();
      return prediosResult.fold(
        (failure) => Left(failure),
        (predios) {
          final filtered = predios.where((p) {
            bool matches = true;
            if (filtro.municipioId != null) {
              matches = matches && p.municipioId == filtro.municipioId;
            }
            if (filtro.vereda != null) {
              matches = matches && p.vereda.contains(filtro.vereda!);
            }
            return matches;
          }).toList();
          return Right(filtered);
        },
      );
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Predio>>> buscarPredio(String query) async {
    try {
      final prediosResult = await getPredios();
      return prediosResult.fold(
        (failure) => Left(failure),
        (predios) {
          final searchResult = predios.where((p) {
            final q = query.toLowerCase();
            return p.nombre.toLowerCase().contains(q) ||
                p.matricula.toLowerCase().contains(q) ||
                p.codigoPredial.toLowerCase().contains(q);
          }).toList();
          return Right(searchResult);
        },
      );
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
