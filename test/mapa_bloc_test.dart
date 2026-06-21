import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:dartz/dartz.dart';
import 'package:siscat/core/errors/failures.dart';
import 'package:siscat/core/usecases/usecase.dart';
import 'package:siscat/features/mapa/domain/usecases/cargar_predios_usecase.dart';
import 'package:siscat/features/mapa/domain/usecases/filtrar_predios_usecase.dart';
import 'package:siscat/features/mapa/domain/usecases/buscar_predio_usecase.dart';
import 'package:siscat/features/mapa/domain/usecases/obtener_preferencias_usecase.dart';
import 'package:siscat/features/mapa/domain/usecases/guardar_preferencias_usecase.dart';
import 'package:siscat/features/mapa/presentation/bloc/mapa_bloc.dart';
import 'package:siscat/features/predio/domain/usecases/get_predios_igac_usecase.dart';
import 'package:siscat/features/mapa/presentation/bloc/mapa_event.dart';
import 'package:siscat/features/mapa/presentation/bloc/mapa_state.dart';
import 'package:siscat/features/mapa/domain/entities/preferencias_mapa.dart';
import 'package:siscat/features/mapa/domain/entities/coordenada.dart';
import 'package:siscat/features/predio/domain/entities/predio.dart';

import 'mapa_bloc_test.mocks.dart';

class MockGetPrediosIgacUseCase extends Mock
    implements GetPrediosIgacUseCase {}

@GenerateMocks([
  CargarPrediosUseCase,
  FiltrarPrediosUseCase,
  BuscarPredioUseCase,
  ObtenerPreferenciasUseCase,
  GuardarPreferenciasUseCase,
])
void main() {
  late MapaBloc bloc;
  late MockCargarPrediosUseCase mockCargarPrediosUseCase;
  late MockFiltrarPrediosUseCase mockFiltrarPrediosUseCase;
  late MockBuscarPredioUseCase mockBuscarPredioUseCase;
  late MockObtenerPreferenciasUseCase mockObtenerPreferenciasUseCase;
  late MockGuardarPreferenciasUseCase mockGuardarPreferenciasUseCase;
  late MockGetPrediosIgacUseCase mockGetPrediosIgacUseCase;

  setUp(() {
    mockCargarPrediosUseCase = MockCargarPrediosUseCase();
    mockFiltrarPrediosUseCase = MockFiltrarPrediosUseCase();
    mockBuscarPredioUseCase = MockBuscarPredioUseCase();
    mockObtenerPreferenciasUseCase = MockObtenerPreferenciasUseCase();
    mockGuardarPreferenciasUseCase = MockGuardarPreferenciasUseCase();
    mockGetPrediosIgacUseCase = MockGetPrediosIgacUseCase();

    bloc = MapaBloc(
      cargarPrediosUseCase: mockCargarPrediosUseCase,
      filtrarPrediosUseCase: mockFiltrarPrediosUseCase,
      buscarPredioUseCase: mockBuscarPredioUseCase,
      obtenerPreferenciasUseCase: mockObtenerPreferenciasUseCase,
      guardarPreferenciasUseCase: mockGuardarPreferenciasUseCase,
      getPrediosIgacUseCase: mockGetPrediosIgacUseCase,
    );
  });

  final tPreferencias = PreferenciasMapa(
    zoom: 12.0,
    centro: const Coordenada(latitud: 4.57, longitud: -74.29),
    capaBase: 'osm',
  );

  final tPredio = Predio(
    id: '1',
    userId: 'u1',
    nombre: 'Test',
    matricula: 'M1',
    codigoPredial: 'C1',
    municipioId: 'Mun1',
    municipioNombre: 'Mun1',
    vereda: 'Ver1',
    direccion: 'Dir1',
    areaHectareas: 1.0,
    areaCatastralHectareas: 1.0,
    avaluoCatastral: 1000,
    usoDeSuelo: 'Uso1',
    areaConstruida: 100,
    tieneConstrucciones: true,
    porcentajeBosque: 10,
    porcentajeAgricola: 10,
    porcentajeZonaAlta: 10,
    porcentajeAgua: 10,
    poligono: null,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );

  final tPredios = [tPredio];

  test('initial state should be MapaState with default preferences', () {
    expect(bloc.state.status, MapaStatus.initial);
    expect(bloc.state.preferencias, isA<PreferenciasMapa>());
  });

  test('should emit [loading, success] when InicializarMapa is successful', () async {
    // arrange
    when(mockObtenerPreferenciasUseCase(any))
        .thenAnswer((_) async => Right(tPreferencias));
    when(mockCargarPrediosUseCase(any))
        .thenAnswer((_) async => Right(tPredios));

    // assert later
    final expected = [
      isA<MapaState>().having((s) => s.status, 'status', MapaStatus.loading),
      isA<MapaState>().having((s) => s.preferencias, 'preferencias', tPreferencias),
      isA<MapaState>().having((s) => s.status, 'status', MapaStatus.success)
          .having((s) => s.predios, 'predios', tPredios),
    ];
    
    // Note: This is a simplified test, real bloc tests might use bloc_test package
    // but I'll use simple expect for now as I don't want to add more dependencies if not needed.
    
    bloc.add(InicializarMapa());
    
    await expectLater(bloc.stream, emitsInOrder(expected));
  });
}
