import 'package:intl/intl.dart';

/// Formateador de moneda colombiana (COP)
/// Ejemplo: $1.234.567,00
class CurrencyFormatter {
  static final _formatter = NumberFormat.currency(
    locale: 'es_CO',
    symbol: '\$',
    decimalDigits: 0,
  );

  static final _formatterWithDecimals = NumberFormat.currency(
    locale: 'es_CO',
    symbol: '\$',
    decimalDigits: 2,
  );

  /// Formatea un valor como moneda COP sin decimales
  static String format(double value) {
    return _formatter.format(value);
  }

  /// Formatea un valor como moneda COP con 2 decimales
  static String formatWithDecimals(double value) {
    return _formatterWithDecimals.format(value);
  }

  /// Formatea un valor como string abreviado
  /// Ejemplo: 1.5M, 250K
  static String formatCompact(double value) {
    if (value >= 1000000000) {
      return '\$${(value / 1000000000).toStringAsFixed(1)}B';
    } else if (value >= 1000000) {
      return '\$${(value / 1000000).toStringAsFixed(1)}M';
    } else if (value >= 1000) {
      return '\$${(value / 1000).toStringAsFixed(0)}K';
    }
    return format(value);
  }
}
