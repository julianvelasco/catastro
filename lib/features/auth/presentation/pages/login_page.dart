import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../../../../core/widgets/siscat_text_field.dart';
import '../../../../core/widgets/siscat_button.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is Authenticated) {
          context.go('/home');
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text('Iniciar sesión')),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              SiscatTextField(label: 'Email', controller: _emailController),
              const SizedBox(height: 12),
              SiscatTextField(
                  label: 'Contraseña',
                  controller: _passwordController,
                  obscureText: true),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                    onPressed: () {}, child: Text('¿Olvidaste tu contraseña?')),
              ),
              const SizedBox(height: 16),
              SiscatButton(
                label: 'Iniciar sesión',
                onPressed: () {
                  context.read<AuthBloc>().add(LoggedIn(
                      _emailController.text, _passwordController.text));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
