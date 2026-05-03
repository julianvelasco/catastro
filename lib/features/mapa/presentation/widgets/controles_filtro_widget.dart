import 'package:flutter/material.dart';
import '../../domain/entities/filtro_zona.dart';

class ControlesFiltroWidget extends StatelessWidget {
  final FiltroZona filtroActual;
  final Function(String?) onMunicipioChanged;
  final Function(String?) onVeredaChanged;
  final VoidCallback onClear;

  const ControlesFiltroWidget({
    super.key,
    required this.filtroActual,
    required this.onMunicipioChanged,
    required this.onVeredaChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Filtrar Predios',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: filtroActual.municipioId,
            decoration: const InputDecoration(
              labelText: 'Municipio',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: null, child: Text('Todos')),
              DropdownMenuItem(value: 'mun_001', child: Text('Suesca')),
              DropdownMenuItem(value: 'mun_002', child: Text('Chocontá')),
              DropdownMenuItem(value: 'mun_003', child: Text('Villapinzón')),
              DropdownMenuItem(value: 'mun_004', child: Text('Sesquilé')),
            ],
            onChanged: onMunicipioChanged,
          ),
          const SizedBox(height: 12),
          TextFormField(
            initialValue: filtroActual.vereda,
            decoration: const InputDecoration(
              labelText: 'Vereda',
              border: OutlineInputBorder(),
              hintText: 'Ej: San Vicente',
            ),
            onChanged: onVeredaChanged,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: onClear,
              child: const Text('Limpiar Filtros'),
            ),
          ),
        ],
      ),
    );
  }
}
