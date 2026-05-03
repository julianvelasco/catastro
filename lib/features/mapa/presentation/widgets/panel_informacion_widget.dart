import 'package:flutter/material.dart';
import '../../../predio/domain/entities/predio.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';

class PanelInformacionWidget extends StatelessWidget {
  final Predio predio;
  final VoidCallback onClose;
  final VoidCallback onNavigateToDetail;
  final VoidCallback onCalculateTax;

  const PanelInformacionWidget({
    super.key,
    required this.predio,
    required this.onClose,
    required this.onNavigateToDetail,
    required this.onCalculateTax,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  predio.nombre,
                  style: AppTypography.h3.copyWith(color: AppColors.primary),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                onPressed: onClose,
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const Divider(),
          _buildInfoRow(Icons.pin_drop, 'Matrícula', predio.matricula),
          _buildInfoRow(Icons.numbers, 'Código Predial', predio.codigoPredial),
          _buildInfoRow(Icons.location_city, 'Municipio', predio.municipioNombre),
          _buildInfoRow(Icons.map, 'Vereda', predio.vereda),
          _buildInfoRow(Icons.straighten, 'Área', '${predio.areaHectareas} Ha'),
          _buildInfoRow(
            Icons.payments,
            'Avalúo',
            CurrencyFormatter.format(predio.avaluoCatastral),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: onNavigateToDetail,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Ver Detalles'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: onCalculateTax,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Calcular Impuesto'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
