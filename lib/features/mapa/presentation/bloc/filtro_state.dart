import 'package:equatable/equatable.dart';
import '../../domain/entities/filtro_zona.dart';

class FiltroState extends Equatable {
  final FiltroZona filtro;

  const FiltroState({
    this.filtro = const FiltroZona(),
  });

  FiltroState copyWith({
    FiltroZona? filtro,
  }) {
    return FiltroState(
      filtro: filtro ?? this.filtro,
    );
  }

  @override
  List<Object?> get props => [filtro];
}
