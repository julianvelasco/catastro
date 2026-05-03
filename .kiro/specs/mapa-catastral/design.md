# Documento de Diseño - Mapa Feature (SISCAT)

## Introducción

Este documento describe el diseño técnico de la Mapa Feature para el Sistema Catastral Digital Multiplataforma (SISCAT). La feature implementa un mapa catastral interactivo utilizando flutter_map, geolocalización, y visualización de predios georreferenciados.

## Arquitectura

### Patrón de Arquitectura
- **Clean Architecture + BLoC** (siguiendo el patrón establecido en SISCAT)
- **Capa de Presentación**: Widgets Flutter, BLoCs, Estados
- **Capa de Dominio**: Casos de Uso, Entidades, Repositorios (interfaces)
- **Capa de Datos**: Implementaciones de repositorios, Fuentes de datos (Firestore, Local)

### Diagrama de Componentes

```
┌─────────────────────────────────────────────────────────────┐
│                    Capa de Presentación                      │
├─────────────────────────────────────────────────────────────┤
│  MapaScreen (Widget)                                         │
│    ├── MapaBloc (BLoC)                                       │
│    ├── FiltroBloc (BLoC)                                     │
│    ├── BusquedaBloc (BLoC)                                   │
│    └── GeolocalizacionBloc (BLoC)                            │
│                                                              │
│  Widgets:                                                    │
│    - FlutterMap                                              │
│    - Marcadores de Predios                                  │
│    - Panel de Información                                    │
│    - Controles de Filtro/Búsqueda                           │
└───────────────────────┬─────────────────────────────────────┘
                        │
┌───────────────────────┼─────────────────────────────────────┐
│                    Capa de Dominio                          │
├─────────────────────────────────────────────────────────────┤
│  Casos de Uso:                                               │
│    - CargarPrediosDelUsuario                                 │
│    - FiltrarPrediosPorZona                                  │
│    - BuscarPredio                                           │
│    - ObtenerUbicacionActual                                 │
│    - GuardarPreferenciasMapa                               │
│                                                              │
│  Entidades:                                                  │
│    - Predio                                                 │
│    - Coordenada                                             │
│    - FiltroZona                                             │
│    - PreferenciasMapa                                       │
│                                                              │
│  Repositorios (Interfaces):                                 │
│    - IPredioRepository                                      │
│    - IGeolocalizacionRepository                             │
│    - IPreferenciasRepository                               │
└───────────────────────┬─────────────────────────────────────┘
                        │
┌───────────────────────┼─────────────────────────────────────┐
│                    Capa de Datos                            │
├─────────────────────────────────────────────────────────────┤
│  Implementaciones de Repositorios:                          │
│    - PredioFirestoreRepository                              │
│    - GeolocalizacionRepository                              │
│    - PreferenciasLocalRepository                            │
│                                                              │
│  Fuentes de Datos:                                          │
│    - Firebase Firestore                                     │
│    - GPS del dispositivo                                    │
│    - SharedPreferences (local)                              │
└─────────────────────────────────────────────────────────────┘
```

## Diseño Detallado

### 1. Entidades del Dominio

#### Predio
```dart
class Predio {
  final String id;
  final String nombre;
  final String matricula;
  final String codigoPredial;
  final String municipioId;
  final String vereda;
  final String direccion;
  final double area; // hectáreas
  final double avaluoCatastral;
  final String usoDeSuelo;
  final Coordenada? coordenadaCentro;
  final List<Coordenada>? poligono; // GeoJSON polygon coordinates
  final bool activo;
  final DateTime fechaCreacion;
  final DateTime fechaActualizacion;
  
  // Constructor, copyWith, equals, hashCode...
}
```

#### Coordenada
```dart
class Coordenada {
  final double latitud;
  final double longitud;
  
  // Métodos de utilidad
  LatLng toLatLng() => LatLng(latitud, longitud);
  double distanciaA(Coordenada otra);
  bool dentroDePoligono(List<Coordenada> poligono);
}
```

#### FiltroZona
```dart
class FiltroZona {
  final String? municipioId;
  final String? vereda;
  final double? radioKm; // Para filtro por radio
  
  bool get tieneFiltro => municipioId != null || vereda != null || radioKm != null;
}
```

#### PreferenciasMapa
```dart
class PreferenciasMapa {
  final double zoom;
  final Coordenada centro;
  final String capaBase; // 'openstreetmap', 'satellite', 'terrain'
  final FiltroZona? filtroZona;
  final bool mostrarUbicacionActual;
  
  // Persistencia
  Map<String, dynamic> toMap();
  static PreferenciasMapa fromMap(Map<String, dynamic> map);
}
```

### 2. Casos de Uso

#### CargarPrediosDelUsuario
```dart
class CargarPrediosDelUsuario {
  final IPredioRepository predioRepository;
  
  Future<List<Predio>> execute(String userId) async {
    return await predioRepository.obtenerPrediosActivosPorUsuario(userId);
  }
}
```

#### FiltrarPrediosPorZona
```dart
class FiltrarPrediosPorZona {
  List<Predio> execute(List<Predio> predios, FiltroZona filtro) {
    return predios.where((predio) {
      if (filtro.municipioId != null && predio.municipioId != filtro.municipioId) {
        return false;
      }
      if (filtro.vereda != null && predio.vereda != filtro.vereda) {
        return false;
      }
      if (filtro.radioKm != null && filtro.centro != null) {
        final distancia = predio.coordenadaCentro?.distanciaA(filtro.centro!);
        return distancia != null && distancia <= filtro.radioKm!;
      }
      return true;
    }).toList();
  }
}
```

#### BuscarPredio
```dart
class BuscarPredio {
  List<Predio> execute(List<Predio> predios, String query) {
    final queryLower = query.toLowerCase();
    return predios.where((predio) {
      return predio.nombre.toLowerCase().contains(queryLower) ||
             predio.matricula.toLowerCase().contains(queryLower) ||
             predio.codigoPredial.toLowerCase().contains(queryLower);
    }).toList();
  }
}
```

#### ObtenerUbicacionActual
```dart
class ObtenerUbicacionActual {
  final IGeolocalizacionRepository geolocalizacionRepository;
  
  Future<Coordenada?> execute() async {
    try {
      return await geolocalizacionRepository.obtenerUbicacionActual();
    } catch (e) {
      // Manejar errores de permisos o GPS
      return null;
    }
  }
}
```

#### GuardarPreferenciasMapa
```dart
class GuardarPreferenciasMapa {
  final IPreferenciasRepository preferenciasRepository;
  
  Future<void> execute(PreferenciasMapa preferencias) async {
    await preferenciasRepository.guardarPreferenciasMapa(preferencias);
  }
}
```

### 3. BLoCs (Business Logic Components)

#### MapaBloc
```dart
class MapaBloc extends Bloc<MapaEvent, MapaState> {
  final CargarPrediosDelUsuario cargarPredios;
  final FiltrarPrediosPorZona filtrarPredios;
  final BuscarPredio buscarPredio;
  final GuardarPreferenciasMapa guardarPreferencias;
  
  MapaBloc({
    required this.cargarPredios,
    required this.filtrarPredios,
    required this.buscarPredio,
    required this.guardarPreferencias,
  }) : super(MapaInitial()) {
    on<CargarPrediosEvent>(_onCargarPredios);
    on<AplicarFiltroEvent>(_onAplicarFiltro);
    on<BuscarPredioEvent>(_onBuscarPredio);
    on<GuardarEstadoMapaEvent>(_onGuardarEstadoMapa);
  }
  
  // Implementación de handlers...
}
```

#### Estados del MapaBloc
```dart
abstract class MapaState {
  const MapaState();
}

class MapaInitial extends MapaState {}

class MapaCargando extends MapaState {}

class MapaCargado extends MapaState {
  final List<Predio> predios;
  final List<Predio> prediosFiltrados;
  final FiltroZona? filtroActual;
  final String? busquedaActual;
  final PreferenciasMapa preferencias;
  
  const MapaCargado({
    required this.predios,
    required this.prediosFiltrados,
    this.filtroActual,
    this.busquedaActual,
    required this.preferencias,
  });
}

class MapaError extends MapaState {
  final String mensaje;
  
  const MapaError(this.mensaje);
}
```

#### Eventos del MapaBloc
```dart
abstract class MapaEvent {
  const MapaEvent();
}

class CargarPrediosEvent extends MapaEvent {
  final String userId;
  
  const CargarPrediosEvent(this.userId);
}

class AplicarFiltroEvent extends MapaEvent {
  final FiltroZona filtro;
  
  const AplicarFiltroEvent(this.filtro);
}

class BuscarPredioEvent extends MapaEvent {
  final String query;
  
  const BuscarPredioEvent(this.query);
}

class GuardarEstadoMapaEvent extends MapaEvent {
  final double zoom;
  final Coordenada centro;
  
  const GuardarEstadoMapaEvent(this.zoom, this.centro);
}
```

### 4. Repositorios

#### IPredioRepository
```dart
abstract class IPredioRepository {
  Future<List<Predio>> obtenerPrediosActivosPorUsuario(String userId);
  Stream<List<Predio>> observarPrediosPorUsuario(String userId);
  Future<Predio?> obtenerPredioPorId(String predioId);
}
```

#### IGeolocalizacionRepository
```dart
abstract class IGeolocalizacionRepository {
  Future<Coordenada?> obtenerUbicacionActual();
  Future<bool> solicitarPermisosUbicacion();
  Stream<Coordenada?> observarCambiosUbicacion();
}
```

#### IPreferenciasRepository
```dart
abstract class IPreferenciasRepository {
  Future<PreferenciasMapa?> obtenerPreferenciasMapa();
  Future<void> guardarPreferenciasMapa(PreferenciasMapa preferencias);
  Future<void> limpiarPreferencias();
}
```

### 5. Implementaciones de Repositorios

#### PredioFirestoreRepository
```dart
class PredioFirestoreRepository implements IPredioRepository {
  final FirebaseFirestore firestore;
  
  @override
  Future<List<Predio>> obtenerPrediosActivosPorUsuario(String userId) async {
    final querySnapshot = await firestore
        .collection('predios')
        .where('userId', isEqualTo: userId)
        .where('activo', isEqualTo: true)
        .get();
    
    return querySnapshot.docs.map((doc) => _predioFromFirestore(doc)).toList();
  }
  
  @override
  Stream<List<Predio>> observarPrediosPorUsuario(String userId) {
    return firestore
        .collection('predios')
        .where('userId', isEqualTo: userId)
        .where('activo', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_predioFromFirestore).toList());
  }
  
  Predio _predioFromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Predio(
      id: doc.id,
      nombre: data['nombre'],
      matricula: data['matricula'],
      // ... otros campos
    );
  }
}
```

#### GeolocalizacionRepository
```dart
class GeolocalizacionRepository implements IGeolocalizacionRepository {
  final Geolocator geolocator;
  
  @override
  Future<Coordenada?> obtenerUbicacionActual() async {
    try {
      final position = await geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
      );
      
      return Coordenada(
        latitud: position.latitude,
        longitud: position.longitude,
      );
    } catch (e) {
      return null;
    }
  }
  
  @override
  Future<bool> solicitarPermisosUbicacion() async {
    final status = await geolocator.requestPermission();
    return status == LocationPermission.always || 
           status == LocationPermission.whileInUse;
  }
}
```

#### PreferenciasLocalRepository
```dart
class PreferenciasLocalRepository implements IPreferenciasRepository {
  final SharedPreferences prefs;
  
  @override
  Future<PreferenciasMapa?> obtenerPreferenciasMapa() async {
    final jsonString = prefs.getString('mapa_preferencias');
    if (jsonString == null) return null;
    
    try {
      final map = jsonDecode(jsonString) as Map<String, dynamic>;
      return PreferenciasMapa.fromMap(map);
    } catch (e) {
      return null;
    }
  }
  
  @override
  Future<void> guardarPreferenciasMapa(PreferenciasMapa preferencias) async {
    final jsonString = jsonEncode(preferencias.toMap());
    await prefs.setString('mapa_preferencias', jsonString);
  }
}
```

### 6. Widgets de Presentación

#### MapaScreen
```dart
class MapaScreen extends StatelessWidget {
  const MapaScreen({super.key});
  
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => MapaBloc(...)),
        BlocProvider(create: (context) => FiltroBloc(...)),
        BlocProvider(create: (context) => BusquedaBloc(...)),
        BlocProvider(create: (context) => GeolocalizacionBloc(...)),
      ],
      child: Scaffold(
        body: Stack(
          children: [
            // Mapa principal
            FlutterMap(
              options: MapOptions(
                center: LatLng(4.60971, -74.08175), // Bogotá por defecto
                zoom: 12.0,
                maxZoom: 18.0,
                minZoom: 3.0,
              ),
              children: [
                // Capa base
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.siscat.siscat',
                ),
                // Capa de marcadores
                MarkerLayer(
                  markers: [], // Se llena desde el estado del BLoC
                ),
                // Capa de ubicación actual
                LocationMarkerLayerWidget(
                  plugin: LocationMarkerPlugin(
                    centerCurrentLocationStream: true,
                  ),
                ),
              ],
            ),
            
            // Controles superpuestos
            Positioned(
              top: 16,
              left: 16,
              child: _buildSearchBar(),
            ),
            
            Positioned(
              top: 16,
              right: 16,
              child: _buildFilterButton(),
            ),
            
            Positioned(
              bottom: 16,
              right: 16,
              child: _buildLocationButton(),
            ),
            
            // Panel de información
            _buildInfoPanel(),
          ],
        ),
      ),
    );
  }
}
```

#### MarcadorPredioWidget
```dart
class MarcadorPredioWidget extends StatelessWidget {
  final Predio predio;
  final VoidCallback onTap;
  
  const MarcadorPredioWidget({
    required this.predio,
    required this.onTap,
  });
  
  @override
  Widget build(BuildContext context) {
    return Marker(
      width: 40,
      height: 40,
      point: predio.coordenadaCentro?.toLatLng() ?? LatLng(0, 0),
      builder: (ctx) => GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: predio.activo ? Colors.green : Colors.grey,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: Center(
            child: Text(
              predio.nombre.substring(0, 1),
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
```

## Propiedades de Corrección

### Propiedad 1: Invariante de Integridad de Predios
**Implementación:** Verificar que `prediosFiltrados.length <= predios.length` en todos los estados del MapaBloc.

### Propiedad 2: Propiedad de Viaje Redondo - Zoom
**Implementación:** Test que verifica `zoomIn(zoomOut(zoom)) == zoom` para todos los niveles de zoom válidos.

### Propiedad 3: Propiedad de Viaje Redondo - Pan
**Implementación:** Test que verifica que mover el mapa y luego volver a la posición original mantenga las coordenadas dentro de un margen de error.

### Propiedad 4: Invariante de Filtrado
**Implementación:** Test que verifica que todos los predios en `prediosFiltrados` cumplan con los criterios del `FiltroZona` actual.

### Propiedad 5: Invariante de Búsqueda
**Implementación:** Test que verifica que todos los resultados de búsqueda contengan la query en nombre, matrícula o código predial.

### Propiedad 6: Propiedad Metamórfica - Zoom y Visibilidad
**Implementación:** Test que verifica que al aumentar el zoom, la cantidad de predios visibles no disminuya (excepto por clustering).

### Propiedad 7: Invariante de Persistencia
**Implementación:** Test que verifica que guardar y recuperar preferencias produzca el mismo objeto.

### Propiedad 8: Invariante de Sincronización
**Implementación:** Test de integración que verifica que cambios en Firestore se reflejen en el mapa dentro de 3 segundos.

### Propiedad 9: Invariante de Geolocalización
**Implementación:** Test de integración que verifica que la ubicación mostrada esté dentro de 50 metros de la ubicación real del GPS.

### Propiedad 10: Propiedad de Idempotencia - Selección de Predio
**Implementación:** Test que verifica que seleccionar el mismo predio múltiples veces produzca el mismo resultado.

## Consideraciones de Implementación

### 1. Rendimiento
- Usar clustering para más de 50 predios en zoom bajo
- Implementar paginación para cargar predios por lotes
- Cachear tiles del mapa localmente
- Optimizar renderizado de polígonos complejos

### 2. Accesibilidad
- Agregar etiquetas semánticas a todos los controles
- Implementar navegación por teclado
- Proporcionar descripciones para lectores de pantalla
- Usar contraste adecuado en marcadores

### 3. Persistencia
- Guardar preferencias en SharedPreferences
- Implementar migración de versiones de preferencias
- Limpiar preferencias al cerrar sesión

### 4. Sincronización
- Usar streams de Firestore para actualizaciones en tiempo real
- Implementar caché offline
- Manejar conflictos de concurrencia

### 5. Seguridad
- Validar permisos de ubicación en Android e iOS
- Sanitizar entradas de búsqueda
- Validar datos de Firestore antes de procesar

## Dependencias

```yaml
dependencies:
  flutter_map: ^5.0.0
  latlong2: ^2.0.1
  geolocator: ^11.0.0
  flutter_map_location_marker: ^7.0.0
  firebase_core: ^3.0.0
  firebase_firestore: ^5.0.0
  firebase_auth: ^5.0.0
  shared_preferences: ^2.2.0
  flutter_bloc: ^8.0.0
  equatable: ^2.0.0
```

## Próximos Pasos

1. Crear estructura de directorios según Clean Architecture
2. Implementar entidades del dominio
3. Implementar casos de uso
4. Implementar repositorios
5. Implementar BLoCs
6. Implementar widgets de presentación
7. Escribir pruebas unitarias y property-based tests
8. Escribir pruebas de integración
9. Realizar pruebas de aceptación

## Notas de Diseño

- El diseño sigue el patrón establecido en SISCAT (Clean Architecture + BLoC)
- Se mantiene consistencia con las features existentes (Auth, Predio)
- Se prepara para integración con la futura Cálculo Feature
- Se prioriza rendimiento y accesibilidad
- Se implementan todas las propiedades de corrección identificadas en los requisitos