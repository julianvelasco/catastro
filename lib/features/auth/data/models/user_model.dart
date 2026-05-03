import '../../domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    required super.name,
    required super.email,
    required super.cedula,
    required super.municipioId,
    super.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      name: json['name'] as String,
      cedula: json['cedula'] as String,
      municipioId: json['municipio_id'] as String,
      role: json['role'] as String? ?? 'propietario',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'cedula': cedula,
      'municipio_id': municipioId,
      'role': role,
    };
  }
}
