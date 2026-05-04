import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../domain/entities/predio.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/siscat_card.dart';
import 'package:intl/intl.dart';

class PredioDetailPage extends StatelessWidget {
  final Predio predio;

  const PredioDetailPage({
    Key? key,
    required this.predio,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      symbol: r'$',
      decimalDigits: 0,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildMainInfo(context, currencyFormat),
                  const SizedBox(height: 24),
                  _buildMapSection(context),
                  const SizedBox(height: 24),
                  _buildSoilClassification(context),
                  const SizedBox(height: 24),
                  _buildTechnicalDetails(context),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        label: const Text('Generar Certificado'),
        icon: const Icon(Icons.picture_as_pdf),
        backgroundColor: AppColors.secondary,
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 120.0,
      floating: false,
      pinned: true,
      backgroundColor: AppColors.primary,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          predio.nombre,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary, AppColors.primaryLight],
              begin: Alignment.bottomRight,
              end: Alignment.topLeft,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMainInfo(BuildContext context, NumberFormat currencyFormat) {
    return SiscatCard(
      child: Column(
        children: [
          _buildInfoRow('Código Predial', predio.codigoPredial),
          _buildInfoRow('Matrícula Inmob.', predio.matricula),
          _buildInfoRow('Uso de Suelo', predio.usoDeSuelo),
          const Divider(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildLargeStat(
                  context, 'Área Total', '${predio.areaHectareas} Ha'),
              _buildLargeStat(context, 'Avalúo',
                  currencyFormat.format(predio.avaluoCatastral)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMapSection(BuildContext context) {
    final center = LatLng(7.8286, -72.4836);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ubicación Geográfica',
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 250,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: center,
                initialZoom: 15.0,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.siscat.app',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: center,
                      width: 80,
                      height: 80,
                      child: const Icon(Icons.location_on,
                          color: AppColors.error, size: 40),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSoilClassification(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Clasificación del Suelo',
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        SiscatCard(
          child: Column(
            children: [
              _buildProgressItem(context, 'Bosque Nativo',
                  predio.porcentajeBosque / 100, Colors.green.shade800),
              const SizedBox(height: 12),
              _buildProgressItem(context, 'Área Agrícola',
                  predio.porcentajeAgricola / 100, Colors.amber),
              const SizedBox(height: 12),
              _buildProgressItem(context, 'Zona Alta / Escarpe',
                  predio.porcentajeZonaAlta / 100, Colors.brown),
              const SizedBox(height: 12),
              _buildProgressItem(context, 'Cuerpos de Agua',
                  predio.porcentajeAgua / 100, Colors.blue),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTechnicalDetails(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Detalles Técnicos',
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        SiscatCard(
          child: Column(
            children: [
              _buildInfoRow('Municipio', predio.municipioNombre),
              _buildInfoRow('Vereda/Sector', predio.vereda),
              _buildInfoRow('Dirección', predio.direccion),
              _buildInfoRow('Área Construida', '${predio.areaConstruida} m²'),
              _buildInfoRow('¿Tiene Construcciones?',
                  predio.tieneConstrucciones ? 'Sí' : 'No'),
              _buildInfoRow('Última Actualización', 'Hace 3 meses'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(color: AppColors.outline, fontSize: 13)),
          Text(value,
              style:
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildLargeStat(BuildContext context, String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
        ),
        Text(
          label,
          style: Theme.of(context)
              .textTheme
              .labelSmall
              ?.copyWith(color: AppColors.outline),
        ),
      ],
    );
  }

  Widget _buildProgressItem(
      BuildContext context, String label, double value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
            Text('${(value * 100).toInt()}%',
                style:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: value,
          backgroundColor: color.withValues(alpha: 0.1),
          valueColor: AlwaysStoppedAnimation<Color>(color),
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
        ),
      ],
    );
  }
}
