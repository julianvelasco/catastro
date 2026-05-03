/// Constantes fiscales para el motor de cálculo catastral colombiano
abstract final class FiscalConstants {
  // ─── COEFICIENTES DE USO DEL SUELO ───
  static const double coefResidencialUrbano = 1.0;
  static const double coefComercial = 1.2;
  static const double coefAgricolaProductivo = 0.85;
  static const double coefForestalProteccion = 0.60;
  static const double coefMinero = 1.4;

  // ─── AJUSTES DE ZONA (descuentos ambientales) ───
  static const double ajusteBosqueMayor30 = -0.12; // −12% incentivo ambiental
  static const double ajusteZonaAlta1800msnm = -0.08; // −8%
  static const double ajusteCuerposAgua = -0.05;  // −5%
  static const double ajusteMaximoAcumulable = -0.25; // máximo −25%
  static const double umbralBosqueParaAjuste = 0.30; // 30% del área

  // ─── TARIFAS MUNICIPALES (‰ del avalúo, ley colombiana) ───
  static const double tarifaRuralMenor5ha = 4.0;  // ‰
  static const double tarifaRural5a50ha = 5.0;     // ‰
  static const double tarifaRuralMayor50ha = 6.0;  // ‰
  static const double tarifaUrbanoEstrato12 = 3.0;  // ‰
  static const double tarifaUrbanoEstrato34 = 5.0;  // ‰
  static const double tarifaUrbanoEstrato56 = 7.0;  // ‰
  static const double tarifaComercial = 8.0;         // ‰

  // ─── UMBRAL DE DISCREPANCIA ───
  static const double umbralDiscrepancia = 0.05; // 5% de diferencia
}
