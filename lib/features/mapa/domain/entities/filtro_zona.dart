import 'package:equatable/equatable.dart';

class FiltroZona extends Equatable {
  final String? municipioId;
  final String? vereda;

  const FiltroZona({
    this.municipioId,
    this.vereda,
  });

  bool get isEmpty => municipioId == null && vereda == null;

  FiltroZona copyWith({
    String? municipioId,
    String? vereda,
  }) {
    return FiltroZona(
      municipioId: municipioId ?? this.municipioId,
      vereda: vereda ?? this.vereda,
    );
  }

  @override
  List<Object?> get props => [municipioId, vereda];
}
