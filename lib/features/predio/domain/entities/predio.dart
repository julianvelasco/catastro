import 'package:equatable/equatable.dart';

class Predio extends Equatable {
  final String id;
  final String userId;
  final String nombre;
  final String matricula;
  final String codigoPredial;
  final String municipioId;
  final String municipioNombre;
  final String vereda;
  final String direccion;
  final double areaHectareas;
  final double areaCatastralHectareas;
  final double avaluoCatastral;
  final String usoDeSuelo; // residencial, comercial, agrícola, forestal, minero
  final double areaConstruida;
  final bool tieneConstrucciones;

  // Clasificación de suelo (porcentajes)
  final double porcentajeBosque;
  final double porcentajeAgricola;
  final double porcentajeZonaAlta;
  final double porcentajeAgua;

  // Polígono en GeoJSON
  final Map<String, dynamic>? poligono;

  // Metadata
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool activo;

  const Predio({
    required this.id,
    required this.userId,
    required this.nombre,
    required this.matricula,
    required this.codigoPredial,
    required this.municipioId,
    required this.municipioNombre,
    required this.vereda,
    required this.direccion,
    required this.areaHectareas,
    required this.areaCatastralHectareas,
    required this.avaluoCatastral,
    required this.usoDeSuelo,
    required this.areaConstruida,
    required this.tieneConstrucciones,
    required this.porcentajeBosque,
    required this.porcentajeAgricola,
    required this.porcentajeZonaAlta,
    required this.porcentajeAgua,
    this.poligono,
    required this.createdAt,
    required this.updatedAt,
    this.activo = true,
  });

  @override
  List<Object?> get props => [
        id,
        userId,
        nombre,
        matricula,
        codigoPredial,
        municipioId,
        municipioNombre,
        vereda,
        direccion,
        areaHectareas,
        areaCatastralHectareas,
        avaluoCatastral,
        usoDeSuelo,
        areaConstruida,
        tieneConstrucciones,
        porcentajeBosque,
        porcentajeAgricola,
        porcentajeZonaAlta,
        porcentajeAgua,
        poligono,
        createdAt,
        updatedAt,
        activo,
      ];
}
