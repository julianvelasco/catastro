import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../bloc/predio_bloc.dart';
import '../../domain/entities/predio.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/siscat_button.dart';
import '../../../../core/widgets/siscat_text_field.dart';

class PredioFormPage extends StatefulWidget {
  final Predio? editingPredio;

  const PredioFormPage({Key? key, this.editingPredio}) : super(key: key);

  @override
  State<PredioFormPage> createState() => _PredioFormPageState();
}

class _PredioFormPageState extends State<PredioFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _uuid = const Uuid();

  late TextEditingController _nombreController;
  late TextEditingController _matriculaController;
  late TextEditingController _codigoPredialController;
  late TextEditingController _direccionController;
  late TextEditingController _veredaController;
  late TextEditingController _areaHectareasController;
  late TextEditingController _areaConstruidaController;
  late TextEditingController _avaluoController;
  late TextEditingController _porcentajeBosqueController;
  late TextEditingController _porcentajeAgricolaController;
  late TextEditingController _porcentajeZonaAltaController;
  late TextEditingController _porcentajeAguaController;

  String _municipioId = '001';
  String _municipioNombre = 'Bogotá D.C.';
  String _usoDeSuelo = 'residencial';
  bool _tieneConstrucciones = false;
  bool _isLoading = false;

  final List<Map<String, String>> _municipios = [
    {'id': '001', 'nombre': 'Bogotá D.C.'},
    {'id': '25001', 'nombre': 'Amazonas'},
    {'id': '05001', 'nombre': 'Antioquia'},
    {'id': '81001', 'nombre': 'Arauca'},
    {'id': '08001', 'nombre': 'Atlántico'},
    {'id': '11001', 'nombre': 'Bolívar'},
    {'id': '12001', 'nombre': 'Boyacá'},
    {'id': '13001', 'nombre': 'Caldas'},
    {'id': '14001', 'nombre': 'Caqueta'},
    {'id': '17001', 'nombre': 'Cauca'},
    {'id': '19001', 'nombre': 'Cesar'},
    {'id': '20001', 'nombre': 'Chocó'},
    {'id': '23001', 'nombre': 'Córdoba'},
    {'id': '25001', 'nombre': 'Cundinamarca'},
    {'id': '27001', 'nombre': 'Guainía'},
    {'id': '41001', 'nombre': 'Guaviare'},
    {'id': '44001', 'nombre': 'Huila'},
    {'id': '47001', 'nombre': 'La Guajira'},
    {'id': '50001', 'nombre': 'Magdalena'},
    {'id': '52001', 'nombre': 'Meta'},
    {'id': '54001', 'nombre': 'Nariño'},
    {'id': '56001', 'nombre': 'Norte de Santander'},
    {'id': '63001', 'nombre': 'Putumayo'},
    {'id': '66001', 'nombre': 'Quindío'},
    {'id': '68001', 'nombre': 'Risaralda'},
    {'id': '73001', 'nombre': 'Santander'},
    {'id': '76001', 'nombre': 'Sucre'},
    {'id': '86001', 'nombre': 'Tolima'},
    {'id': '88001', 'nombre': 'Valle del Cauca'},
    {'id': '97001', 'nombre': 'Vaupés'},
    {'id': '99001', 'nombre': 'Vichada'},
  ];

  final List<String> _usosDeSuelo = [
    'residencial',
    'comercial',
    'industrial',
    'agrícola',
    'forestal',
    'minero',
    'protección',
    'mixto',
  ];

  @override
  void initState() {
    super.initState();
    final p = widget.editingPredio;
    _nombreController = TextEditingController(text: p?.nombre ?? '');
    _matriculaController = TextEditingController(text: p?.matricula ?? '');
    _codigoPredialController =
        TextEditingController(text: p?.codigoPredial ?? '');
    _direccionController = TextEditingController(text: p?.direccion ?? '');
    _veredaController = TextEditingController(text: p?.vereda ?? '');
    _areaHectareasController =
        TextEditingController(text: p?.areaHectareas.toString() ?? '');
    _areaConstruidaController =
        TextEditingController(text: p?.areaConstruida.toString() ?? '');
    _avaluoController =
        TextEditingController(text: p?.avaluoCatastral.toString() ?? '');
    _porcentajeBosqueController =
        TextEditingController(text: p?.porcentajeBosque.toString() ?? '0');
    _porcentajeAgricolaController =
        TextEditingController(text: p?.porcentajeAgricola.toString() ?? '0');
    _porcentajeZonaAltaController =
        TextEditingController(text: p?.porcentajeZonaAlta.toString() ?? '0');
    _porcentajeAguaController =
        TextEditingController(text: p?.porcentajeAgua.toString() ?? '0');

    if (p != null) {
      _municipioId = p.municipioId;
      _municipioNombre = p.municipioNombre;
      _usoDeSuelo = p.usoDeSuelo;
      _tieneConstrucciones = p.tieneConstrucciones;
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _matriculaController.dispose();
    _codigoPredialController.dispose();
    _direccionController.dispose();
    _veredaController.dispose();
    _areaHectareasController.dispose();
    _areaConstruidaController.dispose();
    _avaluoController.dispose();
    _porcentajeBosqueController.dispose();
    _porcentajeAgricolaController.dispose();
    _porcentajeZonaAltaController.dispose();
    _porcentajeAguaController.dispose();
    super.dispose();
  }

  void _savePredio() {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final now = DateTime.now();
    final areaHa = double.tryParse(_areaHectareasController.text) ?? 0;
    final avaluo = double.tryParse(_avaluoController.text) ?? 0;

    final areaCatastral = areaHa * 0.9;

    final newPredio = Predio(
      id: widget.editingPredio?.id ?? _uuid.v4(),
      userId: widget.editingPredio?.userId ?? 'u1',
      nombre: _nombreController.text.trim(),
      matricula: _matriculaController.text.trim(),
      codigoPredial: _codigoPredialController.text.trim(),
      municipioId: _municipioId,
      municipioNombre: _municipioNombre,
      vereda: _veredaController.text.trim(),
      direccion: _direccionController.text.trim(),
      areaHectareas: areaHa,
      areaCatastralHectareas: areaCatastral,
      avaluoCatastral: avaluo,
      usoDeSuelo: _usoDeSuelo,
      areaConstruida: double.tryParse(_areaConstruidaController.text) ?? 0,
      tieneConstrucciones: _tieneConstrucciones,
      porcentajeBosque: double.tryParse(_porcentajeBosqueController.text) ?? 0,
      porcentajeAgricola:
          double.tryParse(_porcentajeAgricolaController.text) ?? 0,
      porcentajeZonaAlta:
          double.tryParse(_porcentajeZonaAltaController.text) ?? 0,
      porcentajeAgua: double.tryParse(_porcentajeAguaController.text) ?? 0,
      poligono: widget.editingPredio?.poligono,
      createdAt: widget.editingPredio?.createdAt ?? now,
      updatedAt: now,
      activo: true,
    );

    if (widget.editingPredio != null) {
      context.read<PredioBloc>().add(UpdatePredioRequested(predio: newPredio));
    } else {
      context.read<PredioBloc>().add(CreatePredioRequested(predio: newPredio));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PredioBloc, PredioState>(
      listener: (context, state) {
        if (state is PredioCreated || state is PredioUpdated) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(widget.editingPredio != null
                  ? 'Predio actualizado correctamente'
                  : 'Predio creado correctamente'),
              backgroundColor: AppColors.success,
            ),
          );
          context.pop();
        } else if (state is PredioError) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(
              widget.editingPredio != null ? 'Editar Predio' : 'Nuevo Predio'),
          centerTitle: false,
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildSectionTitle('Información Básica'),
              const SizedBox(height: 12),
              SiscatTextField(
                label: 'Nombre del Predio',
                controller: _nombreController,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: SiscatTextField(
                      label: 'Matrícula',
                      controller: _matriculaController,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SiscatTextField(
                      label: 'Código Predial',
                      controller: _codigoPredialController,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _municipioId,
                decoration: InputDecoration(
                  labelText: 'Municipio',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                items: _municipios.map((m) {
                  return DropdownMenuItem(
                    value: m['id'],
                    child: Text(m['nombre']!),
                  );
                }).toList(),
                onChanged: (v) {
                  setState(() {
                    _municipioId = v!;
                    _municipioNombre =
                        _municipios.firstWhere((m) => m['id'] == v)['nombre']!;
                  });
                },
              ),
              const SizedBox(height: 12),
              SiscatTextField(
                label: 'Vereda / Barrio',
                controller: _veredaController,
              ),
              const SizedBox(height: 12),
              SiscatTextField(
                label: 'Dirección',
                controller: _direccionController,
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('Características Físicas'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: SiscatTextField(
                      label: 'Área (ha)',
                      controller: _areaHectareasController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SiscatTextField(
                      label: 'Avalúo Catastral',
                      controller: _avaluoController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _usoDeSuelo,
                decoration: InputDecoration(
                  labelText: 'Uso de Suelo',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                items: _usosDeSuelo.map((u) {
                  return DropdownMenuItem(value: u, child: Text(u));
                }).toList(),
                onChanged: (v) => setState(() => _usoDeSuelo = v!),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                title: const Text('¿Tiene construcciones?'),
                value: _tieneConstrucciones,
                onChanged: (v) => setState(() => _tieneConstrucciones = v),
                contentPadding: EdgeInsets.zero,
              ),
              if (_tieneConstrucciones) ...[
                const SizedBox(height: 12),
                SiscatTextField(
                  label: 'Área Construida (m²)',
                  controller: _areaConstruidaController,
                  keyboardType: TextInputType.number,
                ),
              ],
              const SizedBox(height: 24),
              _buildSectionTitle('Clasificación del Suelo (%)'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: SiscatTextField(
                      label: 'Bosque',
                      controller: _porcentajeBosqueController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SiscatTextField(
                      label: 'Agrícola',
                      controller: _porcentajeAgricolaController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: SiscatTextField(
                      label: 'Zona Alta',
                      controller: _porcentajeZonaAltaController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SiscatTextField(
                      label: 'Agua',
                      controller: _porcentajeAguaController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              SiscatButton(
                label: widget.editingPredio != null
                    ? 'Actualizar Predio'
                    : 'Crear Predio',
                onPressed: _isLoading ? () {} : _savePredio,
                loading: _isLoading,
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
    );
  }
}
