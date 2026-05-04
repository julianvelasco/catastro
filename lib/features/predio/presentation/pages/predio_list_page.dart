import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/predio_bloc.dart';
import '../widgets/predio_card.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../../../features/auth/presentation/bloc/auth_state.dart';

class PredioListPage extends StatefulWidget {
  const PredioListPage({Key? key}) : super(key: key);

  @override
  State<PredioListPage> createState() => _PredioListPageState();
}

class _PredioListPageState extends State<PredioListPage> {
  @override
  void initState() {
    super.initState();
    _loadPredios();
  }

  void _loadPredios() {
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      context.read<PredioBloc>().add(GetPrediosRequested(userId: authState.user.id));
    } else {
      context.read<PredioBloc>().add(const GetPrediosRequested(userId: 'u1'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Mis Predios'),
        centerTitle: false,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadPredios),
          IconButton(icon: const Icon(Icons.filter_list_outlined), onPressed: () {}),
        ],
      ),
      body: BlocBuilder<PredioBloc, PredioState>(
        builder: (context, state) {
          if (state is PredioLoading) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primary));
          } else if (state is PrediosLoaded) {
            if (state.predios.isEmpty) return _buildEmptyState();
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.predios.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final p = state.predios[index];
                return PredioCard(
                  building: p,
                  onTap: () => context.push('/predio-detail', extra: p),
                );
              },
            );
          } else if (state is PredioError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: AppColors.error),
                  const SizedBox(height: 16),
                  Text('Error al cargar predios', style: Theme.of(context).textTheme.titleMedium),
                  Text(state.message),
                  const SizedBox(height: 16),
                  ElevatedButton(onPressed: _loadPredios, child: const Text('Reintentar')),
                ],
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/predio-form'),
        label: const Text('Nuevo Predio'),
        icon: const Icon(Icons.add),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.landscape_outlined, size: 100, color: AppColors.outline.withAlpha(77)),
            const SizedBox(height: 24),
            Text('No tienes predios registrados', textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: AppColors.secondary, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text('Registra tus propiedades para gestionar el pago de impuestos y trámites catastrales.',
                textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.outline)),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => context.push('/predio-form'),
              icon: const Icon(Icons.add),
              label: const Text('Empezar ahora'),
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)),
            ),
          ],
        ),
      ),
    );
  }
}