import 'package:get_it/get_it.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/data/datasources/auth_remote_ds.dart';
import 'features/auth/data/datasources/auth_local_ds.dart';
import 'features/auth/domain/usecases/login_usecase.dart';
import 'features/auth/domain/usecases/register_usecase.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'dart:async';

final GetIt di = GetIt.instance;

Future<void> setupDI() async {
  // Datasources (dummy implementations can be added later)
  di.registerFactory<AuthRemoteDataSource>(() => _DummyRemoteDS());
  di.registerFactory<AuthLocalDataSource>(() => _DummyLocalDS());
  // Repository implementation
  di.registerFactory<AuthRepository>(() => AuthRepositoryImpl(
      remote: di<AuthRemoteDataSource>(), local: di<AuthLocalDataSource>()));
  // Use cases
  di.registerFactory<LoginUseCase>(() => LoginUseCase(di<AuthRepository>()));
  di.registerFactory<RegisterUseCase>(
      () => RegisterUseCase(di<AuthRepository>()));
  // Bloc
  di.registerFactory<AuthBloc>(() => AuthBloc(
      loginUseCase: di<LoginUseCase>(),
      registerUseCase: di<RegisterUseCase>()));
}

// Simple dummy implementations for now (to satisfy DI at startup)
class _DummyRemoteDS implements AuthRemoteDataSource {
  @override
  Future<Map<String, dynamic>> login(String email, String password) async {
    return {'id': 'u1', 'name': 'Demo', 'email': email};
  }

  @override
  Future<Map<String, dynamic>> register(
      String name, String email, String password) async {
    return {'id': 'u2', 'name': name, 'email': email};
  }
}

class _DummyLocalDS implements AuthLocalDataSource {
  Map<String, dynamic>? _cache;
  @override
  Future<void> cacheUser(Map<String, dynamic> user) async {
    _cache = user;
  }

  @override
  Future<Map<String, dynamic>?> getCachedUser() async {
    return _cache;
  }

  @override
  Future<void> clearUser() async {
    _cache = null;
  }
}

T sl<T extends Object>() => di<T>();
