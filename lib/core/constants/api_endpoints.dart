/// URLs base y endpoints de la API SISCAT
abstract final class ApiEndpoints {
  static const String baseUrl = 'https://api.siscat.co/api/v1';

  // ─── AUTH ───
  static const String authRegister = '$baseUrl/auth/register';
  static const String authLogin = '$baseUrl/auth/login';
  static const String authRefresh = '$baseUrl/auth/refresh';
  static const String authLogout = '$baseUrl/auth/logout';
  static const String authForgotPassword = '$baseUrl/auth/forgot-password';

  // ─── PREDIOS ───
  static const String predios = '$baseUrl/predios';
  static String predioDetalle(String id) => '$baseUrl/predios/$id';

  // ─── CÁLCULO ───
  static const String calculoEstimar = '$baseUrl/calculo/estimar';
  static String calculoHistorial(String predioId) =>
      '$baseUrl/calculo/historial/$predioId';
  static String calculoTarifas(String municipioId) =>
      '$baseUrl/calculo/tarifas/$municipioId';

  // ─── GEOESPACIAL ───
  static const String geoClassify = '$baseUrl/geo/classify';
  static String geoCatastro(String matricula) =>
      '$baseUrl/geo/catastro/$matricula';
  static const String geoArea = '$baseUrl/geo/area';

  // ─── IMPUGNACIONES ───
  static const String impugnaciones = '$baseUrl/impugnaciones';
  static String impugnacionAdjuntos(String id) =>
      '$baseUrl/impugnaciones/$id/adjuntos';

  // ─── MUNICIPIOS ───
  static const String municipios = '$baseUrl/municipios';
  static String municipioTarifas(String id) =>
      '$baseUrl/municipios/$id/tarifas';

  // ─── CAPAS DE MAPA ───
  static const String osmTileUrl =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const String esriSatelliteUrl =
      'https://server.arcgisonline.com/ArcGIS/rest/services/'
      'World_Imagery/MapServer/tile/{z}/{y}/{x}';
  static const String openTopoUrl =
      'https://a.tile.opentopomap.org/{z}/{x}/{y}.png';
  static const String igacWmsUrl =
      'https://mapa.igac.gov.co/geoserver/wms';
}
