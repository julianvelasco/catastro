import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/mapa_bloc.dart';
import '../bloc/mapa_state.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';

class MapaLeyendaWidget extends StatelessWidget {
  const MapaLeyendaWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MapaBloc, MapaState>(
      builder: (context, state) {
        final bool isOsmLayer = state.preferencias.capaBase == 'osm';

        return Positioned(
          bottom: 100, // Adjust position as needed
          left: 16,
          child: Card(
            color: Colors.white.withOpacity(0.9),
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Leyenda',
                    style: AppTypography.h4.copyWith(color: AppColors.primary),
                  ),
                  const Divider(height: 16),
                  _buildLegendItem(
                    Icons.layers,
                    isOsmLayer ? 'OpenStreetMap' : 'ArcGIS Satellite',
                    isOsmLayer ? 'Capa base de mapa estándar.' : 'Capa base de mapa satelital.',
                  ),
                  const SizedBox(height: 8),
                  _buildLegendItem(
                    Icons.circle,
                    'Clúster de Predios',
                    'Agrupa predios cercanos para una mejor visualización.',
                    iconColor: AppColors.primary, // Cluster color
                  ),
                  // Add more items if needed, e.g., for selected predios
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLegendItem(IconData icon, String title, String description, {Color? iconColor}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 20,
          color: iconColor ?? Colors.grey,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              Text(
                description,
                style: const TextStyle(fontSize: 10, color: Colors.grey),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
