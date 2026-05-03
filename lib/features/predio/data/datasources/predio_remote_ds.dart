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
    return [];
  }

  @override
  Future<PredioModel> getPredioById(String id) async {
    throw UnimplementedError();
  }

  @override
  Future<String> createPredio(PredioModel edificio) async {
    return '';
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
