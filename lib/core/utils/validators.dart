/// Validaciones para formularios SISCAT
class Validators {
  /// Valida formato de correo electrónico
  static String? email(String? value) {
    if (value == null || value.isEmpty) {
      return 'El correo electrónico es requerido';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Ingresa un correo electrónico válido';
    }
    return null;
  }

  /// Valida contraseña (mínimo 6 caracteres)
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'La contraseña es requerida';
    }
    if (value.length < 6) {
      return 'La contraseña debe tener al menos 6 caracteres';
    }
    return null;
  }

  /// Valida que el campo no esté vacío
  static String? required(String? value, [String fieldName = 'Este campo']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName es requerido';
    }
    return null;
  }

  /// Valida número de cédula colombiana (6 a 10 dígitos)
  static String? cedula(String? value) {
    if (value == null || value.isEmpty) {
      return 'La cédula es requerida';
    }
    final cleanValue = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanValue.length < 6 || cleanValue.length > 10) {
      return 'Ingresa un número de cédula válido (6-10 dígitos)';
    }
    return null;
  }

  /// Valida matrícula inmobiliaria (formato XX-XXXXXX)
  static String? matricula(String? value) {
    if (value == null || value.isEmpty) {
      return 'La matrícula inmobiliaria es requerida';
    }
    final matriculaRegex = RegExp(r'^\d{3}-\d{1,6}$');
    if (!matriculaRegex.hasMatch(value)) {
      return 'Formato: XXX-XXXXXX (ej: 042-123456)';
    }
    return null;
  }

  /// Valida un valor numérico positivo
  static String? positiveNumber(String? value, [String fieldName = 'El valor']) {
    if (value == null || value.isEmpty) {
      return '$fieldName es requerido';
    }
    final number = double.tryParse(value.replaceAll(',', '.'));
    if (number == null || number <= 0) {
      return '$fieldName debe ser un número positivo';
    }
    return null;
  }
}
