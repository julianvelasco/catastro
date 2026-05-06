import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/predio.dart';
import '../../domain/repositories/predio_repository.dart';
import '../datasources/igac_wfs_datasource.dart';
import '../datasources/predio_remote_ds.dart';
import '../models/predio_model.dart';

class PredioRepositoryImpl implements PredioRepository {
  final PredioRemoteDataSource remoteDataSource;
  final IgacWfsDatasource igacWfsDatasource;

  PredioRepositoryImpl({
    required this.remoteDataSource,
    required this.igacWfsDatasource,
  });

  @override
  Future<Either<Failure, List<Predio>>> getPrediosPublicos(String bbox) async {
    try {
      final predios = await igacWfsDatasource.getPrediosInBbox(bbox);
      return Right(predios);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Predio>>> getPrediosByUserId(
      String userId) async {
    try {
      final predios = await remoteDataSource.getPrediosByUserId(userId);
      return Right(predios);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Predio>> getPredioById(String predioId) async {
    try {
      final predio = await remoteDataSource.getPredioById(predioId);
      return Right(predio);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> createPredio(Predio predio) async {
    try {
      final predioModel = PredioModel(
        id: '',
        userId: predio.userId,
        nombre: predio.nombre,
        matricula: predio.matricula,
        codigoPredial: predio.codigoPredial,
        municipioId: predio.municipioId,
        municipioNombre: predio.municipioNombre,
        vereda: predio.vereda,
        direccion: predio.direccion,
        areaHectareas: predio.areaHectareas,
        areaCatastralHectareas: predio.areaCatastralHectareas,
        avaluoCatastral: predio.avaluoCatastral,
        usoDeSuelo: predio.usoDeSuelo,
        areaConstruida: predio.areaConstruida,
        tieneConstrucciones: predio.tieneConstrucciones,
        porcentajeBosque: predio.porcentajeBosque,
        porcentajeAgricola: predio.porcentajeAgricola,
        porcentajeZonaAlta: predio.porcentajeZonaAlta,
        porcentajeAgua: predio.porcentajeAgua,
        poligono: predio.poligono,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        activo: true,
      );

      final id = await remoteDataSource.createPredio(predioModel);
      return Right(id);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updatePredio(Predio predio) async {
    try {
      final predioModel = PredioModel(
        id: predio.id,
        userId: predio.userId,
        nombre: predio.nombre,
        matricula: predio.matricula,
        codigoPredial: predio.codigoPredial,
        municipioId: predio.municipioId,
        municipioNombre: predio.municipioNombre,
        vereda: predio.vereda,
        direccion: predio.direccion,
        areaHectareas: predio.areaHectareas,
        areaCatastralHectareas: predio.areaCatastralHectareas,
        avaluoCatastral: predio.avaluoCatastral,
        usoDeSuelo: predio.usoDeSuelo,
        areaConstruida: predio.areaConstruida,
        tieneConstrucciones: predio.tieneConstrucciones,
        porcentajeBosque: predio.porcentajeBosque,
        porcentajeAgricola: predio.porcentajeAgricola,
        porcentajeZonaAlta: predio.porcentajeZonaAlta,
        porcentajeAgua: predio.porcentajeAgua,
        poligono: predio.poligono,
        createdAt: predio.createdAt,
        updatedAt: DateTime.now(),
        activo: predio.activo,
      );

      await remoteDataSource.updatePredio(predioModel);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deletePredio(String predioId) async {
    try {
      await remoteDataSource.deletePredio(predioId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Predio>> getPredioByMatricula(String matricula) async {
    try {
      final predio = await remoteDataSource.getPredioByMatricula(matricula);
      if (predio == null) {
        return Left(ServerFailure('Predio no encontrado'));
      }
      return Right(predio);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
