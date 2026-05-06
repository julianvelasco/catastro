import 'package:flutter_test/flutter_test.dart';
import 'package:siscat/features/predio/domain/entities/predio.dart';

void main() {
  final tPredio = Predio(
    id: '1',
    userId: 'user1',
    nombre: 'Predio A',
    matricula: 'MAT123',
    codigoPredial: 'CP123',
    municipioId: 'M1',
    municipioNombre: 'Municipio 1',
    vereda: 'Vereda 1',
    direccion: 'Calle 1',
    areaHectareas: 10.0,
    areaCatastralHectareas: 10.0,
    avaluoCatastral: 100000.0,
    usoDeSuelo: 'residencial',
    areaConstruida: 100.0,
    tieneConstrucciones: true,
    porcentajeBosque: 0.1,
    porcentajeAgricola: 0.8,
    porcentajeZonaAlta: 0.05,
    porcentajeAgua: 0.05,
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
    activo: true,
  );

  test('debe verificar que la entidad Predio se iguala correctamente por valor', () {
    final tPredio2 = Predio(
      id: '1',
      userId: 'user1',
      nombre: 'Predio A',
      matricula: 'MAT123',
      codigoPredial: 'CP123',
      municipioId: 'M1',
      municipioNombre: 'Municipio 1',
      vereda: 'Vereda 1',
      direccion: 'Calle 1',
      areaHectareas: 10.0,
      areaCatastralHectareas: 10.0,
      avaluoCatastral: 100000.0,
      usoDeSuelo: 'residencial',
      areaConstruida: 100.0,
      tieneConstrucciones: true,
      porcentajeBosque: 0.1,
      porcentajeAgricola: 0.8,
      porcentajeZonaAlta: 0.05,
      porcentajeAgua: 0.05,
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 1),
      activo: true,
    );

    expect(tPredio, equals(tPredio2));
  });
}
