import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String id;
  final String name;
  final String email;
  final String cedula;
  final String municipioId;
  final String role;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.cedula,
    required this.municipioId,
    this.role = 'propietario',
  });

  @override
  List<Object> get props => [id, name, email, cedula, municipioId, role];
}
