import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/predio.dart';
import '../../../../core/widgets/siscat_card.dart';
import '../../../../core/constants/app_colors.dart';

class PredioCard extends StatelessWidget {
  final Predio building;
  final VoidCallback? onTap;

  const PredioCard({
    Key? key,
    required this.building,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SiscatCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  building.nombre,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.secondary,
                      ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              _buildUsoBadge(context, building.usoDeSuelo),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            building.municipioNombre,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildInfoItem(
                  context,
                  Icons.straighten,
                  '${building.areaHectareas.toStringAsFixed(2)} ha',
                  'Área',
                ),
              ),
              Expanded(
                child: _buildInfoItem(
                  context,
                  Icons.attach_money,
                  '\$${building.avaluoCatastral.toStringAsFixed(0)}',
                  'Avalúo',
                ),
              ),
              Expanded(
                child: _buildInfoItem(
                  context,
                  Icons.home_outlined,
                  building.tieneConstrucciones ? 'Sí' : 'No',
                  'Const.',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUsoBadge(BuildContext context, String uso) {
    Color badgeColor;
    switch (uso.toLowerCase()) {
      case 'residencial':
        badgeColor = AppColors.accent;
        break;
      case 'comercial':
        badgeColor = AppColors.warning;
        break;
      case 'agrícola':
        badgeColor = AppColors.primary;
        break;
      default:
        badgeColor = AppColors.outline;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColor.withAlpha(25),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: badgeColor.withAlpha(128)),
      ),
      child: Text(
        uso.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: badgeColor,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  Widget _buildInfoItem(BuildContext context, IconData icon, String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: AppColors.outline),
            const SizedBox(width: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.outline,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.secondary,
              ),
        ),
      ],
    );
  }
}