import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/preferencias_mapa.dart';
import '../../domain/repositories/preferencias_repository.dart';
import '../datasources/mapa_local_ds.dart';

class PreferenciasRepositoryImpl implements PreferenciasRepository {
  final MapaLocalDataSource dataSource;

  PreferenciasRepositoryImpl({required this.dataSource});

  @override
  Future<Either<Failure, PreferenciasMapa>> getPreferencias() async {
    try {
      final prefs = await dataSource.getPreferencias();
      return Right(prefs ?? PreferenciasMapa.defaultPreferences());
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> savePreferencias(
      PreferenciasMapa preferencias) async {
    try {
      await dataSource.savePreferencias(preferencias);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }
}
