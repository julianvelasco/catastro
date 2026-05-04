import '../models/predio_model.dart';

abstract class PredioRemoteDataSource {
  Future<List<PredioModel>> getPrediosByUserId(String userId);
  Future<PredioModel> getPredioById(String edificioId);
  Future<String> createPredio(PredioModel edificio);
  Future<void> updatePredio(PredioModel edificio);
  Future<void> deletePredio(String edificioId);
  Future<PredioModel?> getPredioByMatricula(String matricula);
}

class PredioRemoteDataSourceImpl implements PredioRemoteDataSource {
  @override
  Future<List<PredioModel>> getPrediosByUserId(String userId) async {
    // Simulamos un retraso de red
    await Future.delayed(const Duration(seconds: 1));

    return [
      PredioModel(
        id: 'p1',
        userId: userId,
        nombre: 'Finca La Esmeralda',
        matricula: '123-45678',
        codigoPredial: '010200030004000',
        municipioId: 'm1',
        municipioNombre: 'Villa del Rosario',
        vereda: 'El Palmar',
        direccion: 'Km 5 vía antigua',
        areaHectareas: 12.5,
        areaCatastralHectareas: 12.5,
        avaluoCatastral: 450000000,
        usoDeSuelo: 'Agrícola',
        areaConstruida: 120,
        tieneConstrucciones: true,
        porcentajeBosque: 20,
        porcentajeAgricola: 70,
        porcentajeZonaAlta: 10,
        porcentajeAgua: 0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      PredioModel(
        id: 'p2',
        userId: userId,
        nombre: 'Lote Urbano Central',
        matricula: '123-99999',
        codigoPredial: '010100550066000',
        municipioId: 'm1',
        municipioNombre: 'Villa del Rosario',
        vereda: 'Centro',
        direccion: 'Calle 10 # 5-20',
        areaHectareas: 0.05,
        areaCatastralHectareas: 0.05,
        avaluoCatastral: 120000000,
        usoDeSuelo: 'Residencial',
        areaConstruida: 0,
        tieneConstrucciones: false,
        porcentajeBosque: 0,
        porcentajeAgricola: 0,
        porcentajeZonaAlta: 0,
        porcentajeAgua: 0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];
  }

  @override
  Future<PredioModel> getPredioById(String id) async {
    throw UnimplementedError();
  }

  @override
  Future<String> createPredio(PredioModel edificio) async {
    return 'new_id';
  }

  @override
  Future<void> updatePredio(PredioModel edificio) async {}

  @override
  Future<void> deletePredio(String id) async {}

  @override
  Future<PredioModel?> getPredioByMatricula(String matricula) async {
    return null;
  }
}
