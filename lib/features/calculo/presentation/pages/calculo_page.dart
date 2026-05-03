import 'package:flutter/material.dart';

class CalculoPage extends StatefulWidget {
  const CalculoPage({Key? key}) : super(key: key);

  @override
  _CalculoPageState createState() => _CalculoPageState();
}

class _CalculoPageState extends State<CalculoPage> {
  int _step = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Calcular impuesto')),
      body: Stepper(
        currentStep: _step,
        onStepContinue: () {
          if (_step < 3) setState(() => _step++);
        },
        onStepCancel: () {
          if (_step > 0) setState(() => _step--);
        },
        steps: [
          Step(title: Text('Paso 1'), content: Text('Seleccionar predio')),
          Step(title: Text('Paso 2'), content: Text('Verificar datos')),
          Step(title: Text('Paso 3'), content: Text('Parámetros municipales')),
          Step(title: Text('Paso 4'), content: Text('Resultado')),
        ],
      ),
    );
  }
}
