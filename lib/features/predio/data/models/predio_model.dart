import '../../domain/entities/predio.dart';

class PredioModel extends Predio {
  const PredioModel({
    required super.id,
    required super.userId,
    required super.nombre,
    required super.matricula,
    required super.codigoPredial,
    required super.municipioId,
    required super.municipioNombre,
    required super.vereda,
    required super.direccion,
    required super.areaHectareas,
    required super.areaCatastralHectareas,
    required super.avaluoCatastral,
    required super.usoDeSuelo,
    required super.areaConstruida,
    required super.tieneConstrucciones,
    required super.porcentajeBosque,
    required super.porcentajeAgricola,
    required super.porcentajeZonaAlta,
    required super.porcentajeAgua,
    super.poligono,
    required super.createdAt,
    required super.updatedAt,
    super.activo,
  });

  factory PredioModel.fromJson(Map<String, dynamic> json) {
    return PredioModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      nombre: json['nombre'] as String,
      matricula: json['matricula'] as String,
      codigoPredial: json['codigoPredial'] as String,
      municipioId: json['municipioId'] as String,
      municipioNombre: json['municipioNombre'] as String,
      vereda: json['vereda'] as String,
      direccion: json['direccion'] as String,
      areaHectareas: (json['areaHectareas'] as num).toDouble(),
      areaCatastralHectareas:
          (json['areaCatastralHectareas'] as num).toDouble(),
      avaluoCatastral: (json['avaluoCatastral'] as num).toDouble(),
      usoDeSuelo: json['usoDeSuelo'] as String,
      areaConstruida: (json['areaConstruida'] as num).toDouble(),
      tieneConstrucciones: json['tieneConstrucciones'] as bool,
      porcentajeBosque: (json['porcentajeBosque'] as num).toDouble(),
      porcentajeAgricola: (json['porcentajeAgricola'] as num).toDouble(),
      porcentajeZonaAlta: (json['porcentajeZonaAlta'] as num).toDouble(),
      porcentajeAgua: (json['porcentajeAgua'] as num).toDouble(),
      poligono: json['poligono'] as Map<String, dynamic>?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      activo: json['activo'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'nombre': nombre,
      'matricula': matricula,
      'codigoPredial': codigoPredial,
      'municipioId': municipioId,
      'municipioNombre': municipioNombre,
      'vereda': vereda,
      'direccion': direccion,
      'areaHectareas': areaHectareas,
      'areaCatastralHectareas': areaCatastralHectareas,
      'avaluoCatastral': avaluoCatastral,
      'usoDeSuelo': usoDeSuelo,
      'areaConstruida': areaConstruida,
      'tieneConstrucciones': tieneConstrucciones,
      'porcentajeBosque': porcentajeBosque,
      'porcentajeAgricola': porcentajeAgricola,
      'porcentajeZonaAlta': porcentajeZonaAlta,
      'porcentajeAgua': porcentajeAgua,
      'poligono': poligono,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'activo': activo,
    };
  }
}
