import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/data/datasources/auth_remote_ds.dart';
import 'features/auth/data/datasources/auth_local_ds.dart';
import 'features/auth/domain/usecases/login_usecase.dart';
import 'features/auth/domain/usecases/register_usecase.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/predio/domain/repositories/predio_repository.dart';
import 'features/predio/data/repositories/predio_repository_impl.dart';
import 'features/predio/data/datasources/predio_remote_ds.dart';
import 'features/predio/data/datasources/igac_wfs_datasource.dart';
import 'package:dio/dio.dart';
import 'features/predio/domain/usecases/get_predios_usecase.dart';
import 'features/predio/domain/usecases/get_predios_igac_usecase.dart';
import 'features/predio/domain/usecases/create_predio_usecase.dart';
import 'features/predio/domain/usecases/update_predio_usecase.dart';
import 'features/predio/domain/usecases/delete_predio_usecase.dart';
import 'features/predio/presentation/bloc/predio_bloc.dart';

// Mapa Imports
import 'features/mapa/data/datasources/geolocalizacion_ds.dart';
import 'features/mapa/data/datasources/mapa_local_ds.dart';
import 'features/mapa/data/repositories/geolocalizacion_repository_impl.dart';
import 'features/mapa/data/repositories/mapa_repository_impl.dart';
import 'features/mapa/data/repositories/preferencias_repository_impl.dart';
import 'features/mapa/domain/repositories/geolocalizacion_repository.dart';
import 'features/mapa/domain/repositories/mapa_repository.dart';
import 'features/mapa/domain/repositories/preferencias_repository.dart';
import 'features/mapa/domain/usecases/buscar_predio_usecase.dart';
import 'features/mapa/domain/usecases/cargar_predios_usecase.dart';
import 'features/mapa/domain/usecases/filtrar_predios_usecase.dart';
import 'features/mapa/domain/usecases/guardar_preferencias_usecase.dart';
import 'features/mapa/domain/usecases/obtener_preferencias_usecase.dart';
import 'features/mapa/domain/usecases/obtener_ubicacion_usecase.dart';
import 'features/mapa/presentation/bloc/mapa_bloc.dart';
import 'features/mapa/presentation/bloc/filtro_bloc.dart';
import 'features/mapa/presentation/bloc/geolocalizacion_bloc.dart';

final GetIt di = GetIt.instance;

Future<void> setupDI() async {
  // --- External ---
  final sharedPreferences = await SharedPreferences.getInstance();
  di.registerSingleton<SharedPreferences>(sharedPreferences);
  di.registerLazySingleton<Dio>(() => Dio());

  // --- Auth ---
  // Datasources
  di.registerFactory<AuthRemoteDataSource>(() => _DummyRemoteDS());
  di.registerFactory<AuthLocalDataSource>(() => _DummyLocalDS());
  // Repository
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

  // --- Predio ---
  // Datasources
  di.registerFactory<PredioRemoteDataSource>(() => PredioRemoteDataSourceImpl());
  di.registerFactory<IgacWfsDatasource>(
      () => IgacWfsDatasourceImpl(dio: di(), sharedPreferences: di()));

  // Repository
  di.registerFactory<PredioRepository>(() => PredioRepositoryImpl(
        remoteDataSource: di<PredioRemoteDataSource>(),
        igacWfsDatasource: di<IgacWfsDatasource>(),
      ));
  // Use cases
  di.registerFactory<GetPrediosUseCase>(
      () => GetPrediosUseCase(di<PredioRepository>()));
  di.registerFactory<GetPrediosIgacUseCase>(
      () => GetPrediosIgacUseCase(di<PredioRepository>()));
  di.registerFactory<CreatePredioUseCase>(
      () => CreatePredioUseCase(di<PredioRepository>()));
  di.registerFactory<UpdatePredioUseCase>(
      () => UpdatePredioUseCase(di<PredioRepository>()));
  di.registerFactory<DeletePredioUseCase>(
      () => DeletePredioUseCase(di<PredioRepository>()));
  // Bloc
  di.registerFactory<PredioBloc>(() => PredioBloc(
        getPrediosUseCase: di<GetPrediosUseCase>(),
        createPredioUseCase: di<CreatePredioUseCase>(),
        updatePredioUseCase: di<UpdatePredioUseCase>(),
        deletePredioUseCase: di<DeletePredioUseCase>(),
      ));

  // --- Mapa ---
  // Datasources
  di.registerLazySingleton<GeolocalizacionDataSource>(
      () => GeolocalizacionDataSourceImpl());
  di.registerLazySingleton<MapaLocalDataSource>(
      () => MapaLocalDataSourceImpl(sharedPreferences: di()));

  // Repositories
  di.registerLazySingleton<GeolocalizacionRepository>(
      () => GeolocalizacionRepositoryImpl(dataSource: di()));
  di.registerLazySingleton<MapaRepository>(() => MapaRepositoryImpl(
        remoteDataSource: di(),
        authRepository: di(),
      ));
  di.registerLazySingleton<PreferenciasRepository>(
      () => PreferenciasRepositoryImpl(dataSource: di()));

  // Use cases
  di.registerLazySingleton(() => BuscarPredioUseCase(di()));
  di.registerLazySingleton(() => CargarPrediosUseCase(di()));
  di.registerLazySingleton(() => FiltrarPrediosUseCase(di()));
  di.registerLazySingleton(() => GuardarPreferenciasUseCase(di()));
  di.registerLazySingleton(() => ObtenerPreferenciasUseCase(di()));
  di.registerLazySingleton(() => ObtenerUbicacionUseCase(di()));

  // Blocs
  di.registerFactory(() => MapaBloc(
        cargarPrediosUseCase: di(),
        filtrarPrediosUseCase: di(),
        buscarPredioUseCase: di(),
        obtenerPreferenciasUseCase: di(),
        guardarPreferenciasUseCase: di(),
        getPrediosIgacUseCase: di(),
      ));
  di.registerFactory(() => FiltroBloc());
  di.registerFactory(() => GeolocalizacionBloc(
        obtenerUbicacionUseCase: di(),
        repository: di(),
      ));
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
