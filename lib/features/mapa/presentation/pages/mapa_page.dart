import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_location_marker/flutter_map_location_marker.dart';
import 'package:latlong2/latlong.dart';
import 'package:go_router/go_router.dart';

import '../../../../injection_container.dart';
import '../../../predio/domain/entities/predio.dart';
import '../bloc/mapa_bloc.dart';
import '../bloc/mapa_event.dart';
import '../bloc/mapa_state.dart';
import '../bloc/filtro_bloc.dart';
import '../bloc/filtro_event.dart';
import '../bloc/filtro_state.dart';
import '../bloc/geolocalizacion_bloc.dart';
import '../bloc/geolocalizacion_event.dart';
import '../bloc/geolocalizacion_state.dart';
import '../widgets/marcador_predio_widget.dart';
import '../widgets/panel_informacion_widget.dart';
import '../widgets/barra_busqueda_widget.dart';
import '../widgets/controles_filtro_widget.dart';
import '../widgets/mapa_leyenda_widget.dart';

class MapaPage extends StatelessWidget {
  const MapaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => di<MapaBloc>()..add(InicializarMapa()),
        ),
        BlocProvider(
          create: (_) => di<FiltroBloc>(),
        ),
        BlocProvider(
          create: (_) => di<GeolocalizacionBloc>()..add(VerificarPermisos()),
        ),
      ],
      child: const MapaView(),
    );
  }
}

class MapaView extends StatefulWidget {
  const MapaView({super.key});

  @override
  State<MapaView> createState() => _MapaViewState();
}

class _MapaViewState extends State<MapaView> {
  final MapController _mapController = MapController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Mapa
          BlocBuilder<MapaBloc, MapaState>(
            builder: (context, state) {
              return FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: LatLng(
                    state.preferencias.centro.latitud,
                    state.preferencias.centro.longitud,
                  ),
                  initialZoom: state.preferencias.zoom,
                  minZoom: 3,
                  maxZoom: 18,
                  onPositionChanged: (position, hasGesture) {
                    if (hasGesture) {
                      context.read<MapaBloc>().add(ActualizarPreferencias(
                            state.preferencias.copyWith(
                              zoom: position.zoom,
                              centro: state.preferencias.centro.copyWith(
                                latitud: position.center.latitude,
                                longitud: position.center.longitude,
                              ),
                            ),
                          ));
                    }
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate: _getUrlTemplate(state.preferencias.capaBase),
                    userAgentPackageName: 'com.siscat.app',
                  ),
                  // Ubicación Actual
                  CurrentLocationLayer(),
                  // Marcadores de Predios
                  MarkerLayer(
                    markers: state.prediosFiltrados.map((predio) {
                      // Nota: En un caso real, el predio debería tener coordenadas.
                      // Por ahora usaremos unas ficticias basadas en el ID si no tiene.
                      final lat = 4.570868 + (int.parse(predio.id) * 0.01);
                      final lng = -74.297333 + (int.parse(predio.id) * 0.01);
                      
                      return Marker(
                        point: LatLng(lat, lng),
                        width: 80,
                        height: 80,
                        child: MarcadorPredioWidget(
                          predio: predio,
                          isSelected: state.predioSeleccionado?.id == predio.id,
                          onTap: () {
                            context.read<MapaBloc>().add(SeleccionarPredio(predio));
                            _mapController.move(LatLng(lat, lng), 15);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ],
              );
            },
          ),

          // Barra de Búsqueda
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 15,
            right: 15,
            child: BarraBusquedaWidget(
              onSearch: (query) {
                context.read<MapaBloc>().add(BuscarPredioEvent(query));
              },
              onClear: () {
                context.read<MapaBloc>().add(const BuscarPredioEvent(''));
              },
              controller: TextEditingController(),
            ),
          ),

          // Controles de Filtro
          Positioned(
            top: MediaQuery.of(context).padding.top + 70,
            right: 15,
            child: BlocBuilder<FiltroBloc, FiltroState>(
              builder: (context, filtroState) {
                return ControlesFiltroWidget(
                  filtroActual: filtroState.filtro,
                  onMunicipioChanged: (value) {
                    context.read<FiltroBloc>().add(CambiarMunicipio(value));
                  },
                  onVeredaChanged: (value) {
                    context.read<FiltroBloc>().add(CambiarVereda(value));
                  },
                  onClear: () {
                    context.read<FiltroBloc>().add(const LimpiarFiltros());
                  },
                );
              },
            ),
          ),

          // Botón Mi Ubicación
          Positioned(
            bottom: 20,
            right: 20,
            child: FloatingActionButton(
              onPressed: () {
                final geoState = context.read<GeolocalizacionBloc>().state;
                if (geoState.tienePermisos) {
                  context.read<GeolocalizacionBloc>().add(ObtenerUbicacionActual());
                } else {
                  context.read<GeolocalizacionBloc>().add(SolicitarPermisos());
                }
              },
              child: const Icon(Icons.my_location),
            ),
          ),

          // Leyenda
          const Positioned(
            bottom: 20,
            left: 20,
            child: MapaLeyendaWidget(),
          ),

          // Panel de Información (si hay predio seleccionado)
          BlocBuilder<MapaBloc, MapaState>(
            builder: (context, state) {
              if (state.predioSeleccionado == null) return const SizedBox.shrink();

              return Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: PanelInformacionWidget(
                  predio: state.predioSeleccionado!,
                  onClose: () {
                    context.read<MapaBloc>().add(const SeleccionarPredio(null));
                  },
                  onNavigateToDetail: () {
                    context.push('/predio-detail', extra: state.predioSeleccionado);
                  },
                  onCalculateTax: () {
                    context.push('/calculo', extra: state.predioSeleccionado);
                  },
                ),
              );
            },
          ),
          
          // Listener para mover el mapa a la ubicación actual
          BlocListener<GeolocalizacionBloc, GeolocalizacionState>(
            listenWhen: (previous, current) => 
                previous.ubicacion != current.ubicacion && current.ubicacion != null,
            listener: (context, state) {
              if (state.ubicacion != null) {
                _mapController.move(
                  LatLng(state.ubicacion!.latitud, state.ubicacion!.longitud),
                  15,
                );
              }
            },
            child: const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  String _getUrlTemplate(String capaBase) {
    switch (capaBase) {
      case 'satelite':
        return 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';
      case 'terreno':
        return 'https://{s}.tile.opentopomap.org/{z}/{x}/{y}.png';
      default:
        return 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png';
    }
  }
}
