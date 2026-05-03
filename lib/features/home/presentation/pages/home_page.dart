import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/siscat_card.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/responsive/responsive_layout.dart';
import '../../../mapa/presentation/pages/mapa_catastral_page.dart';
import '../../../../injection_container.dart' as di;

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  final List<_NavItem> _navItems = const [
    _NavItem(
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
        label: 'Inicio'),
    _NavItem(
        icon: Icons.map_outlined, activeIcon: Icons.map_rounded, label: 'Mapa'),
    _NavItem(
        icon: Icons.landscape_outlined,
        activeIcon: Icons.landscape_rounded,
        label: 'Predios'),
    _NavItem(
        icon: Icons.calculate_outlined,
        activeIcon: Icons.calculate_rounded,
        label: 'Calcular'),
    _NavItem(
        icon: Icons.person_outlined,
        activeIcon: Icons.person_rounded,
        label: 'Perfil'),
  ];

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobile: _buildMobileLayout(),
      tablet: _buildTabletLayout(),
      desktop: _buildDesktopLayout(),
    );
  }

  // ═══════════════════════════════════════════
  // MOBILE LAYOUT
  // ═══════════════════════════════════════════
  Widget _buildMobileLayout() {
    return Scaffold(
      body: _getPage(_selectedIndex),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        backgroundColor: Theme.of(context).colorScheme.surface,
        indicatorColor: AppColors.primaryContainer,
        destinations: _navItems
            .map((item) => NavigationDestination(
                  icon: Icon(item.icon),
                  selectedIcon: Icon(item.activeIcon, color: AppColors.primary),
                  label: item.label,
                ))
            .toList(),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/calculo'),
        icon: const Icon(Icons.calculate_outlined),
        label: const Text('Nuevo cálculo'),
      ).animate().scale(
            delay: 500.ms,
            duration: 300.ms,
            begin: const Offset(0, 0),
            end: const Offset(1, 1),
            curve: Curves.easeOutBack,
          ),
    );
  }

  // ═══════════════════════════════════════════
  // TABLET LAYOUT
  // ═══════════════════════════════════════════
  Widget _buildTabletLayout() {
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) =>
                setState(() => _selectedIndex = index),
            backgroundColor: Theme.of(context).colorScheme.surface,
            indicatorColor: AppColors.primaryContainer,
            leading: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.landscape_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
            destinations: _navItems
                .map((item) => NavigationRailDestination(
                      icon: Icon(item.icon),
                      selectedIcon:
                          Icon(item.activeIcon, color: AppColors.primary),
                      label: Text(item.label),
                    ))
                .toList(),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: _getPage(_selectedIndex)),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════
  // DESKTOP LAYOUT
  // ═══════════════════════════════════════════
  Widget _buildDesktopLayout() {
    return Scaffold(
      body: Row(
        children: [
          // Sidebar fijo (240dp)
          Container(
            width: 240,
            color: Theme.of(context).colorScheme.surface,
            child: Column(
              children: [
                // Header del sidebar
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.landscape_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'SISCAT',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                const SizedBox(height: 8),
                // Nav items
                ..._navItems.asMap().entries.map((entry) {
                  final index = entry.key;
                  final item = entry.value;
                  final isSelected = index == _selectedIndex;

                  return Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                    child: ListTile(
                      leading: Icon(
                        isSelected ? item.activeIcon : item.icon,
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textDisabled,
                      ),
                      title: Text(
                        item.label,
                        style: TextStyle(
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w400,
                          color: isSelected ? AppColors.primary : null,
                        ),
                      ),
                      selected: isSelected,
                      selectedTileColor: AppColors.primaryContainer,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      onTap: () => setState(() => _selectedIndex = index),
                    ),
                  );
                }),
                const Spacer(),
                // Información del usuario en la parte inferior
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: AppColors.primary,
                          child: Text(
                            'CR',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Carlos R.',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                'Tunja, Boyacá',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textDisabled,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: _getPage(_selectedIndex)),
        ],
      ),
    );
  }

  Widget _getPage(int index) {
    switch (index) {
      case 0:
        return const _DashboardContent();
      case 1:
        return const MapaCatastralPage();
      case 2:
        return const Center(child: Text('Mis Predios'));
      case 3:
        return const Center(child: Text('Calcular Impuesto'));
      case 4:
        return const Center(child: Text('Perfil'));
      default:
        return const _DashboardContent();
    }
  }
}

// ═══════════════════════════════════════════
// CONTENIDO DEL DASHBOARD
// ═══════════════════════════════════════════
class _DashboardContent extends StatelessWidget {
  const _DashboardContent();

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    String saludo;
    if (hour < 12) {
      saludo = 'Buenos días';
    } else if (hour < 18) {
      saludo = 'Buenas tardes';
    } else {
      saludo = 'Buenas noches';
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Saludo personalizado
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$saludo, Carlos',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ).animate().fadeIn(duration: 400.ms),
                      const SizedBox(height: 4),
                      Text(
                        _formattedDate(),
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                ),
                // Badge del municipio + avatar
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.location_on,
                        size: 14,
                        color: AppColors.primary,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Tunja',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    'CR',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            // Grid de métricas 2x2
            LayoutBuilder(
              builder: (context, constraints) {
                final crossAxisCount = constraints.maxWidth > 600 ? 4 : 2;
                return GridView.count(
                  crossAxisCount: crossAxisCount,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.5,
                  children: [
                    _MetricCard(
                      title: 'Mis predios',
                      value: '3',
                      icon: Icons.landscape_outlined,
                      color: AppColors.primary,
                    ),
                    _MetricCard(
                      title: 'Última consulta',
                      value: '28 Abr',
                      icon: Icons.schedule_outlined,
                      color: AppColors.accent,
                    ),
                    _MetricCard(
                      title: 'Impuesto est.',
                      value: CurrencyFormatter.formatCompact(2450000),
                      icon: Icons.paid_outlined,
                      color: AppColors.success,
                    ),
                    _MetricCard(
                      title: 'Discrepancias',
                      value: '1',
                      icon: Icons.warning_amber_outlined,
                      color: AppColors.warning,
                      isAlert: true,
                    ),
                  ]
                      .animate(interval: 100.ms)
                      .fadeIn(duration: 300.ms)
                      .slideY(begin: 0.1, end: 0),
                );
              },
            ),
            const SizedBox(height: 28),
            // Sección predios recientes
            const Text(
              'Predios recientes',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            ..._buildRecentPredios(context),
          ],
        ),
      ),
    );
  }

  String _formattedDate() {
    final now = DateTime.now();
    final months = [
      '',
      'enero',
      'febrero',
      'marzo',
      'abril',
      'mayo',
      'junio',
      'julio',
      'agosto',
      'septiembre',
      'octubre',
      'noviembre',
      'diciembre'
    ];
    final days = [
      '',
      'lunes',
      'martes',
      'miércoles',
      'jueves',
      'viernes',
      'sábado',
      'domingo'
    ];
    return '${days[now.weekday]}, ${now.day} de ${months[now.month]} de ${now.year}';
  }

  List<Widget> _buildRecentPredios(BuildContext context) {
    final predios = [
      _PredioPreview(
        nombre: 'Finca La Esperanza',
        municipio: 'Tunja, Boyacá',
        area: '12.5 ha',
        tipo: 'Agrícola',
        impuesto: '\$1.275.000',
      ),
      _PredioPreview(
        nombre: 'Lote El Roble',
        municipio: 'Tunja, Boyacá',
        area: '3.2 ha',
        tipo: 'Forestal',
        impuesto: '\$485.000',
      ),
      _PredioPreview(
        nombre: 'Parcela San José',
        municipio: 'Duitama, Boyacá',
        area: '8.7 ha',
        tipo: 'Mixto',
        impuesto: '\$690.000',
      ),
    ];

    return predios
        .asMap()
        .entries
        .map(
          (entry) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: entry.value,
          ),
        )
        .toList()
        .animate(interval: 120.ms)
        .fadeIn(duration: 300.ms)
        .slideX(begin: 0.05, end: 0);
  }
}

// ═══════════════════════════════════════════
// COMPONENTES AUXILIARES DEL DASHBOARD
// ═══════════════════════════════════════════
class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final bool isAlert;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.isAlert = false,
  });

  @override
  Widget build(BuildContext context) {
    return SiscatCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              if (isAlert)
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColors.warning,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PredioPreview extends StatelessWidget {
  final String nombre;
  final String municipio;
  final String area;
  final String tipo;
  final String impuesto;

  const _PredioPreview({
    required this.nombre,
    required this.municipio,
    required this.area,
    required this.tipo,
    required this.impuesto,
  });

  @override
  Widget build(BuildContext context) {
    return SiscatCard(
      decorativeIcon: Icons.landscape_outlined,
      onTap: () {},
      child: Row(
        children: [
          // Miniatura mapa simulada
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.primaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.map_outlined,
              color: AppColors.primary,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          // Info del predio
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nombre,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$municipio · $area · $tipo',
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.5),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  impuesto,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.success,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textDisabled,
          ),
        ],
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}
