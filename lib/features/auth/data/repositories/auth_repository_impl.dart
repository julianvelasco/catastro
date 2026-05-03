import 'dart:math';
import 'package:dartz/dartz.dart';

import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_ds.dart';
import '../datasources/auth_local_ds.dart';
import '../../../../core/errors/failures.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remote;
  final AuthLocalDataSource local;

  AuthRepositoryImpl({required this.remote, required this.local});

  @override
  Future<Either<Failure, User>> login(String email, String password) async {
    try {
      final data = await remote.login(email, password);
      final user = User(
          id: data['id'] ?? '${Random().nextInt(9999)}',
          name: data['name'] ?? 'Usuario',
          email: email,
          cedula: data['cedula'] ?? '',
          municipioId: data['municipio_id'] ?? '001');
      await local.cacheUser({
        'id': user.id,
        'name': user.name,
        'email': user.email,
        'cedula': user.cedula,
        'municipio_id': user.municipioId
      });
      return Right(user);
    } catch (_) {
      return Left(ServerFailure('Error de autenticación'));
    }
  }

  @override
  Future<Either<Failure, User>> register(
      String name, String email, String password) async {
    try {
      final data = await remote.register(name, email, password);
      final user = User(
          id: data['id'] ?? '${Random().nextInt(9999)}',
          name: name,
          email: email,
          cedula: data['cedula'] ?? '',
          municipioId: data['municipio_id'] ?? '001');
      await local.cacheUser({
        'id': user.id,
        'name': user.name,
        'email': user.email,
        'cedula': user.cedula,
        'municipio_id': user.municipioId
      });
      return Right(user);
    } catch (_) {
      return Left(ServerFailure('Error al registrar'));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    await local.clearUser();
    return const Right(null);
  }

  @override
  Future<Either<Failure, User>> getCurrentUser() async {
    try {
      final data = await local.getCachedUser();
      if (data != null) {
        return Right(User(
          id: data['id'] ?? '',
          name: data['name'] ?? '',
          email: data['email'] ?? '',
          cedula: data['cedula'] ?? '',
          municipioId: data['municipio_id'] ?? '',
        ));
      }
      return Left(CacheFailure('No hay usuario cacheado'));
    } catch (_) {
      return Left(CacheFailure('Error al obtener usuario'));
    }
  }
}
